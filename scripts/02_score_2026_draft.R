# =====================================================
# 2026 NBA Draft Review
# Script 02: Score 2026 Draft Class
# =====================================================

library(dplyr)
library(writexl)

# 1. Load trained model from Project 1 -----------------

rookie_model <- readRDS(
  "C:/Users/danth/OneDrive/Documents/dashboard/NBA_Rookie_Success_Model/predicting-nba-career-success/outputs/models/rookie_model_no_pick.rds"
)

# 2. Load prepared 2026 data ---------------------------

draft_2026_model_data <- readRDS(
  "outputs/data/draft_2026_model_data.rds"
)

# 3. Keep only players with complete model inputs -------

draft_2026_scoring_data <- draft_2026_model_data %>%
  filter(
    !is.na(draft_pick),
    !is.na(draft_age),
    !is.na(height_inches),
    !is.na(weight),
    !is.na(PPG),
    !is.na(RPG),
    !is.na(APG),
    !is.na(SPG),
    !is.na(BPG),
    !is.na(AST_TO),
    !is.na(college_ts_pct)
  )

# 4. Score players -------------------------------------

draft_2026_scores <- draft_2026_scoring_data %>%
  mutate(
    probability = predict(
      rookie_model,
      newdata = draft_2026_scoring_data,
      type = "response"
    ),
    NBA_Success_Score = round(probability * 100, 1)
  ) %>%
  arrange(desc(NBA_Success_Score)) %>%
  mutate(
    Model_Rank = row_number(),
    Draft_Rank = draft_pick,
    Value_Difference = Draft_Rank - Model_Rank
  )

# 5. Create steals and reaches -------------------------

biggest_steals <- draft_2026_scores %>%
  arrange(desc(Value_Difference)) %>%
  slice_head(n = 10)

biggest_reaches <- draft_2026_scores %>%
  arrange(Value_Difference) %>%
  slice_head(n = 10)

team_grades <- draft_2026_scores %>%
  group_by(Team) %>%
  summarise(
    Picks = n(),
    Avg_Success_Score = round(mean(NBA_Success_Score), 1),
    Best_Player = Player[which.max(NBA_Success_Score)],
    Best_Score = max(NBA_Success_Score),
    .groups = "drop"
  ) %>%
  arrange(desc(Avg_Success_Score))

# 6. Save outputs --------------------------------------

dir.create("outputs/reports", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/data", recursive = TRUE, showWarnings = FALSE)

saveRDS(
  draft_2026_scores,
  "outputs/data/draft_2026_scores.rds"
)

write_xlsx(
  list(
    Full_2026_Rankings = draft_2026_scores,
    Biggest_Steals = biggest_steals,
    Biggest_Reaches = biggest_reaches,
    Team_Grades = team_grades
  ),
  "outputs/reports/2026_NBA_Draft_Model_Grades.xlsx"
)

# 7. Quick checks --------------------------------------

head(draft_2026_scores, 10)
biggest_steals
biggest_reaches
team_grades
