library(readxl)
library(here)
library(dplyr)
library(stringr)
library(tidyr)
source(here::here("R/utils.R"))
source(here::here("data-raw/functions.R"))

#> Import dictionaries

dict_census <- read_excel(
  here("data-raw/dictionary_census.xlsx"),
  sheet = "subdictionary"
  )

dict_pnad <- read_excel(
  here("data-raw/dictionary_pnad.xlsx"),
  sheet = "subdictionary"
)

#> Add "Work" category variables, available in the RM-level census source
#> but absent from dict_census/dict_pnad. Excludes renocup (already tracked
#> under Income). PNAD (2012-2024) has no equivalent columns, so Work is
#> census-only (2000, 2010).
dict_atlas <- read_excel(here("data-raw/dictionary_atlas.xlsx"), sheet = 1)
dict_work <- dict_atlas %>%
  filter(category == "Work", variable != "renocup")
dict_census <- bind_rows(dict_census, dict_work)

#> Import PNAD data base (2012-2024, "Total B" sheet = totals without race breakdown)
pnad_dat <- read_excel(here("data-raw/adh_radar_base_2012_2024.xlsx"), sheet = "Total B")
#> Convert column names to lower
names(pnad_dat) <- tolower(names(pnad_dat))
#> Simplify and standardize metro names
pnad_dat <- pnad_dat %>%
  filter(agregacao == "Região Metropolitana/Integrada") %>%
  rename(name_metro = nome, year = ano) %>%
  mutate(
    name_metro = str_remove(name_metro, "Região Metropolitana de "),
    name_metro = str_remove(name_metro, "Região Administrativa Integrada de Desenvolvimento da "),
    name_metro = str_remove(name_metro, " \\(\\w{2}\\)$"),
    name_metro = str_trim(name_metro)
  )

#> Drop some variables and convert to numeric
pnad_dat <- pnad_dat %>%
  select(-agregacao, -codigo) %>%
  mutate(across(idhm:popocup18m, as.numeric))

#> Compute population age-groups (0-14), (15-64), (65+)
#> popt excludes people without income, so the total has to be poptot
pnad_dat <- pnad_dat %>%
  mutate(
    pop_young = poptot - pop15m,
    pop_adult = pop15m - pop65m,
    pop_elder = pop65m
  )

#> Select only columns in the dictionary
pnad_dat <- pnad_dat %>%
  select(year, name_metro, all_of(dict_pnad$variable))

#> Import Census Data
#> OBS: there is both a 20 RMs Excel sheet and a 24 RMs Excel sheet
#> I import the more complete 24 RMs sheet.
census_dat <- read_excel(
  here("data-raw/atlas_data/dados_florianopolis/base final RM Florianขpolis/A - Base 24 RMs 2000_2010.xlsx")
  )

#> Convert column names to lower
names(census_dat) <- tolower(names(census_dat))

#> Drop full NA columns, standardize id columns and metro names
census_dat <- census_dat %>%
  select(where(~!any(is.na(.x)))) %>%
  rename(code_metro = codrm, name_metro = nome_rm, year = ano) %>%
  mutate(
    name_metro = stringr::str_remove(name_metro, " \\(.+\\)"),
    name_metro = stringr::str_remove(name_metro, "(RM )|(RIDE )"),
    name_metro = stringr::str_remove(name_metro, " e Litoral Norte"),
    name_metro = str_replace(name_metro, "Rio Janeiro", "Rio de Janeiro"),
    name_metro = str_replace(name_metro, "Teresina_Timon", "Grande Teresina")
  )

#> OBS: despite this, these data bases don't share the same metro regions

x1 <- unique(pnad_dat$name_metro)
x2 <- unique(census_dat$name_metro)
x1 = x1[order(x1)]
x2 = x2[order(x2)]

#> Select only variables in the dictionary and convert to numeric

#> Compute population columns

#> Add up men and women by age and year, and classify into broader age groups
pop <- sum_population_by_age(census_dat, id = "code_metro") |>
  mutate(
    age_group = case_when(
      age_min < 15 ~ "young",
      age_min < 65 ~ "adult",
      TRUE ~ "elder"
    )
  ) |>
  summarise(pop = sum(pop), .by = c("code_metro", "year", "age_group")) |>
  pivot_wider(
    names_from = "age_group",
    names_prefix = "pop_",
    values_from = "pop"
  )

#> Join with original Census data
census_dat <- left_join(census_dat, pop, by = c("code_metro", "year"))

#> Select only columns in the dictionary
census_dat <- census_dat %>%
  select(name_metro, year, all_of(dict_census$variable))

#> Stack tables
#> OBS: Census data runs through 2000 and 2010 while PNAD data runs through
#> 2012-2024
unique(census_dat$year)
unique(pnad_dat$year)

#> Convert some column names
census_dat <- census_dat %>%
  rename(anosest = e_anosestudo, poptot = pop)

#> bind_rows (not rbind) since Work columns only exist in census_dat;
#> pnad_dat rows get NA for those variables
dat <- bind_rows(census_dat, pnad_dat)

#> Adjust income values for inflation
dat <- inflate_income(dat)

readr::write_csv(dat, here("data/rmdata.csv"))
readr::write_csv(bind_rows(dict_pnad, dict_work), here("data/dict_rm.csv"))
