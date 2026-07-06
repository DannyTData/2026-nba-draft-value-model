# =====================================================
# 2026 NBA Draft Value Model
# Script 03: Create Polished Portfolio Charts
# =====================================================

library(dplyr)
library(ggplot2)
library(ggrepel)

draft_2026_scores <- readRDS("outputs/data/draft_2026_scores.rds")

dir.create("outputs/figures", recursive = TRUE, showWarnings = FALSE)

# Branding ------------------------------------------------

navy <- "#0B1F3A"
blue <- "#1D428A"
green <- "#2E8B57"
red <- "#C8102E"
gray_text <- "grey35"

theme_danny <- theme_minimal(base_size = 14) +
  theme(
    plot.title = element_text(face = "bold", size = 21, color = navy),
    plot.subtitle = element_text(size = 12, color = gray_text),
    axis.title = element_text(face = "bold", color = navy),
    axis.text = element_text(color = "grey25"),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    plot.caption = element_text(size = 10, color = "grey45", hjust = 0),
    plot.margin = margin(15, 20, 15, 15)
  )

footer <- "Source: 2026 NBA Draft Value Model | Created by Danny Thompson"

# 1. Top 15 Success Scores ----------------------------

top_scores <- draft_2026_scores %>%
  arrange(desc(NBA_Success_Score)) %>%
  slice_head(n = 15)

p1 <- ggplot(
  top_scores,
  aes(
    x = reorder(Player, NBA_Success_Score),
    y = NBA_Success_Score
  )
) +
  geom_col(fill = blue, width = 0.75) +
  coord_flip() +
  geom_text(
    aes(label = round(NBA_Success_Score, 1)),
    hjust = -0.2,
    size = 4,
    color = navy
  ) +
  ylim(0, 105) +
  labs(
    title = "Top 15 NBA Success Scores",
    subtitle = "2026 draft prospects with the strongest model-based success profiles",
    x = NULL,
    y = "NBA Success Score",
    caption = footer
  ) +
  theme_danny

ggsave(
  "outputs/figures/top_15_success_scores.png",
  p1,
  width = 11,
  height = 8,
  dpi = 300
)

# 2. Biggest Draft Steals -----------------------------

biggest_steals <- draft_2026_scores %>%
  arrange(desc(Value_Difference)) %>%
  slice_head(n = 10)

p2 <- ggplot(
  biggest_steals,
  aes(
    x = reorder(Player, Value_Difference),
    y = Value_Difference
  )
) +
  geom_col(fill = green, width = 0.75) +
  coord_flip() +
  geom_text(
    aes(label = Value_Difference),
    hjust = -0.2,
    size = 4,
    color = navy
  ) +
  labs(
    title = "Biggest Draft Steals",
    subtitle = "Players the model ranked higher than their actual draft position",
    x = NULL,
    y = "Draft value difference",
    caption = footer
  ) +
  theme_danny

ggsave(
  "outputs/figures/biggest_draft_steals.png",
  p2,
  width = 11,
  height = 8,
  dpi = 300
)

# 3. Biggest Draft Reaches ----------------------------

biggest_reaches <- draft_2026_scores %>%
  arrange(Value_Difference) %>%
  slice_head(n = 10)

p3 <- ggplot(
  biggest_reaches,
  aes(
    x = reorder(Player, -Value_Difference),
    y = Value_Difference
  )
) +
  geom_col(fill = red, width = 0.75) +
  coord_flip() +
  geom_text(
    aes(label = Value_Difference),
    hjust = 1.25,
    size = 4,
    color = "white"
  ) +
  labs(
    title = "Biggest Draft Reaches",
    subtitle = "Players drafted earlier than their model-based ranking",
    x = NULL,
    y = "Draft value difference",
    caption = footer
  ) +
  theme_danny

ggsave(
  "outputs/figures/biggest_draft_reaches.png",
  p3,
  width = 11,
  height = 8,
  dpi = 300
)

# 4. Draft Pick vs Success Score ----------------------

outliers <- draft_2026_scores %>%
  arrange(desc(abs(Value_Difference))) %>%
  slice_head(n = 12)

p4 <- ggplot(
  draft_2026_scores,
  aes(
    x = draft_pick,
    y = NBA_Success_Score
  )
) +
  geom_point(color = blue, size = 3, alpha = 0.85) +
  geom_smooth(
    method = "lm",
    se = FALSE,
    color = red,
    linewidth = 1
  ) +
  geom_text_repel(
    data = outliers,
    aes(label = Player),
    size = 3.6,
    max.overlaps = 100
  ) +
  labs(
    title = "Draft Pick vs NBA Success Score",
    subtitle = "Model evaluation compared with actual 2026 draft position",
    x = "Draft pick",
    y = "NBA Success Score",
    caption = footer
  ) +
  theme_danny

ggsave(
  "outputs/figures/draft_pick_vs_success_score.png",
  p4,
  width = 11,
  height = 8,
  dpi = 300
)

# Print charts ----------------------------------------

print(p1)
print(p2)
print(p3)
print(p4)