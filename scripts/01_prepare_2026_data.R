# =====================================================
# 2026 NBA Draft Review
# Script 01: Prepare 2026 Draft Data
# =====================================================

library(readxl)
library(dplyr)
library(stringr)
library(writexl)

# 1. Helper Functions ---------------------------------

clean_name <- function(x) {
  x %>%
    str_to_lower() %>%
    str_replace_all("\\.", "") %>%
    str_replace_all(",", "") %>%
    str_replace_all(" jr$| sr$| ii$| iii$| iv$", "") %>%
    str_squish()
}

height_to_inches <- function(x) {
  feet <- as.numeric(str_extract(as.character(x), "^[0-9]+"))
  inches <- as.numeric(str_extract(as.character(x), "(?<=-)[0-9]+"))
  feet * 12 + inches
}


# 2. Load Data ----------------------------------------

drafted_players <- read_excel(
  "data/2026_NBA_Draft_Analysis.xlsx",
  sheet = "Drafted_Players"
)

college_stats <- read_excel(
  "data/2026_NBA_Draft_Analysis.xlsx",
  sheet = "College_Stats"
)

advanced_stats <- read_excel(
  "data/2026_NBA_Draft_Analysis.xlsx",
  sheet = "Advanced_Stats"
)

# 3. Clean Drafted Players ----------------------------

drafted_clean <- drafted_players %>%
  filter(!is.na(Player)) %>%
  mutate(
    player_clean = clean_name(Player),
    draft_pick = as.numeric(Pick),
    height_inches = height_to_inches(HT),
    weight = as.numeric(str_extract(as.character(WT), "[0-9]+")),
    draft_age = as.numeric(Age)
  ) %>%
  select(
    Player,
    player_clean,
    Team,
    draft_pick,
    height_inches,
    weight,
    draft_age
  )


# 4. Clean College Stats ------------------------------

college_clean <- college_stats %>%
  filter(!is.na(fullName)) %>%
  mutate(
    player_clean = clean_name(fullName),
    PPG = as.numeric(`Points / Game`),
    RPG = as.numeric(`Rebs / Game`),
    APG = as.numeric(`Assists / Game`),
    SPG = as.numeric(`Steals / Game`),
    BPG = as.numeric(`Blocks / Game`),
    TPG = as.numeric(`Turnovers / Game`),
    AST_TO = if_else(TPG > 0, APG / TPG, NA_real_)
  ) %>%
  select(
    player_clean,
    PPG,
    RPG,
    APG,
    SPG,
    BPG,
    AST_TO
  )

advanced_clean <- advanced_stats %>%
  filter(!is.na(fullName)) %>%
  mutate(
    player_clean = clean_name(fullName),
    college_ts_pct = as.numeric(`True Shooting %`),
    college_ts_pct = if_else(
      college_ts_pct > 1,
      college_ts_pct / 100,
      college_ts_pct
    )
  ) %>%
  select(
    player_clean,
    college_ts_pct
  )

# 5. Merge Draft Info + College Stats -----------------

draft_2026_model_data <- drafted_clean %>%
  left_join(college_clean, by = "player_clean") %>%
  left_join(advanced_clean, by = "player_clean")


# 6. Check Missing Values -----------------------------

missing_stats <- draft_2026_model_data %>%
  filter(
    is.na(PPG) |
      is.na(RPG) |
      is.na(APG) |
      is.na(SPG) |
      is.na(BPG) |
      is.na(AST_TO)
  ) %>%
  select(Player, Team, draft_pick)

missing_weights <- draft_2026_model_data %>%
  filter(is.na(weight)) %>%
  select(Player, Team, draft_pick, height_inches, weight)


# 7. Save Prepared Data -------------------------------

dir.create("outputs/data", recursive = TRUE, showWarnings = FALSE)

saveRDS(
  draft_2026_model_data,
  "outputs/data/draft_2026_model_data.rds"
)

write_xlsx(
  list(
    Draft_2026_Model_Data = draft_2026_model_data,
    Missing_Stats = missing_stats,
    Missing_Weights = missing_weights
  ),
  "outputs/data/2026_prepared_data_check.xlsx"
)


# 8. Quick Checks -------------------------------------

missing_stats

missing_weights

draft_2026_model_data %>%
  summarise(
    total_players = n(),
    missing_ppg = sum(is.na(PPG)),
    missing_weight = sum(is.na(weight)),
    missing_ast_to = sum(is.na(AST_TO)),
    missing_ts = sum(is.na(college_ts_pct))
  )