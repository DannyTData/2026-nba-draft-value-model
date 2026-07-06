# =====================================================
# 2026 NBA Draft Value Model
# Script 04: Export Player Rankings and Team Grades
# =====================================================

library(dplyr)
library(writexl)

draft_2026_scores <- readRDS("outputs/data/draft_2026_scores.rds")

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

player_rankings <- draft_2026_scores %>%
  arrange(Model_Rank) %>%
  select(
    Model_Rank,
    Draft_Rank,
    Player,
    Team,
    NBA_Success_Score,
    probability,
    Value_Difference,
    draft_age,
    height_inches,
    weight,
    PPG,
    RPG,
    APG,
    SPG,
    BPG,
    AST_TO,
    college_ts_pct
  ) %>%
  mutate(
    probability = round(probability * 100, 1),
    college_ts_pct = round(college_ts_pct * 100, 1)
  )

biggest_steals <- player_rankings %>%
  arrange(desc(Value_Difference)) %>%
  slice_head(n = 15)

biggest_reaches <- player_rankings %>%
  arrange(Value_Difference) %>%
  slice_head(n = 15)

team_grades <- player_rankings %>%
  group_by(Team) %>%
  summarise(
    Picks_Scored = n(),
    Avg_Success_Score = round(mean(NBA_Success_Score), 1),
    Best_Player = Player[which.max(NBA_Success_Score)],
    Best_Player_Score = max(NBA_Success_Score),
    Avg_Value_Difference = round(mean(Value_Difference), 1),
    .groups = "drop"
  ) %>%
  arrange(desc(Avg_Success_Score))

write_xlsx(
  list(
    Player_Rankings = player_rankings,
    Biggest_Steals = biggest_steals,
    Biggest_Reaches = biggest_reaches,
    Team_Grades = team_grades
  ),
  "outputs/tables/2026_Draft_Model_Results.xlsx"
)

player_rankings %>% head(10)
team_grades