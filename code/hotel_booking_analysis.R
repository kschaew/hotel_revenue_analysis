# Hotel Booking Behavior and Revenue Insights Analysis

# ---- 1. Load packages ----

library(dplyr)
library(ggplot2)
library(readr)
library(readxl)

# ---- 2. Load data ----

csv_path <- "data/hotel_reservations.csv"
xlsx_path <- "data/hotel_reservations.xlsx"

if (file.exists(csv_path)) {
  hotel <- read_csv(csv_path, show_col_types = FALSE)
} else if (file.exists(xlsx_path)) {
  hotel <- read_excel(xlsx_path)
} else if (file.exists("Hotel Reservations.csv")) {
  hotel <- read_csv("Hotel Reservations.csv", show_col_types = FALSE)
} else if (file.exists("Hotel Reservations.xlsx")) {
  hotel <- read_excel("Hotel Reservations.xlsx")
} else {
  stop("Data file not found. Place hotel_reservations.csv or hotel_reservations.xlsx in the data/ folder.")
}

hotel <- as.data.frame(hotel)

# Create output folder for figures.
if (!dir.exists("outputs")) {
  dir.create("outputs")
}

# ---- 3. Basic data preparation ----

hotel <- hotel %>%
  mutate(
    family_status = ifelse(no_of_children >= 1, "Family", "Non-family"),
    family_size_group = ifelse(no_of_children >= 2, "Family with 2+ children", "Other"),
    repeated_guest_label = ifelse(repeated_guest == 1, "Repeated", "Non-repeated"),
    booking_status = as.factor(booking_status),
    room_type_reserved = as.factor(room_type_reserved),
    arrival_year = as.factor(arrival_year),
    arrival_month = as.factor(arrival_month),
    market_segment_type = as.factor(market_segment_type),
    type_of_meal_plan = as.factor(type_of_meal_plan),
    family_status = as.factor(family_status),
    family_size_group = as.factor(family_size_group),
    repeated_guest_label = as.factor(repeated_guest_label)
  )

# For price-related analysis, exclude zero or negative room prices because they are
# unlikely to represent standard paid bookings.
hotel_paid <- hotel %>%
  filter(avg_price_per_room > 0)

# A stricter version is used for selected revenue comparisons by excluding market
# segments that may not represent typical leisure/commercial room pricing.
hotel_revenue <- hotel_paid %>%
  filter(!market_segment_type %in% c("Complementary", "Aviation", "Corporate"))

# ---- 4. Descriptive summaries ----

total_customers <- sum(hotel$no_of_adults, hotel$no_of_children, na.rm = TRUE)
visitor_counts <- c(
  Adults = sum(hotel$no_of_adults, na.rm = TRUE),
  Children = sum(hotel$no_of_children, na.rm = TRUE)
)

family_counts <- table(hotel$family_status)
room_counts <- table(hotel$room_type_reserved)
year_counts <- table(hotel$arrival_year)
month_counts <- table(hotel$arrival_month)
segment_counts <- table(hotel$market_segment_type)
repeated_guest_counts <- table(hotel$repeated_guest_label)
meal_plan_counts <- table(hotel$type_of_meal_plan)
previous_cancellation_counts <- table(hotel$no_of_previous_cancellations)

print("Total customers:")
print(total_customers)

print("Visitor counts:")
print(visitor_counts)

print("Family customer counts:")
print(family_counts)

print("Room type counts:")
print(room_counts)

print("Market segment counts:")
print(segment_counts)

print("Repeated guest counts:")
print(repeated_guest_counts)

print("Lead time summary:")
print(summary(hotel$lead_time))

print("Average room price summary for paid bookings:")
print(summary(hotel_paid$avg_price_per_room))

# ---- 5. Visualization: customer composition ----

visitor_df <- data.frame(
  visitor_type = names(visitor_counts),
  count = as.numeric(visitor_counts)
)

p_visitors <- ggplot(visitor_df, aes(x = visitor_type, y = count)) +
  geom_col() +
  labs(
    title = "Visitor Composition",
    x = "Visitor type",
    y = "Count"
  ) +
  theme_minimal()

print(p_visitors)
ggsave("outputs/visitor_composition.png", p_visitors, width = 7, height = 5)

family_df <- as.data.frame(family_counts)
colnames(family_df) <- c("family_status", "count")

p_family <- ggplot(family_df, aes(x = family_status, y = count)) +
  geom_col() +
  labs(
    title = "Family vs. Non-family Bookings",
    x = "Customer type",
    y = "Number of bookings"
  ) +
  theme_minimal()

print(p_family)
ggsave("outputs/family_customer_counts.png", p_family, width = 7, height = 5)

# ---- 6. Visualization: room type preferences ----

room_df <- as.data.frame(room_counts)
colnames(room_df) <- c("room_type", "count")

p_room <- ggplot(room_df, aes(x = room_type, y = count)) +
  geom_col() +
  labs(
    title = "Room Type Reservation Counts",
    x = "Room type",
    y = "Number of bookings"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_room)
ggsave("outputs/room_type_counts.png", p_room, width = 8, height = 5)

p_family_room <- hotel %>%
  count(room_type_reserved, family_status) %>%
  group_by(room_type_reserved) %>%
  mutate(ratio = n / sum(n)) %>%
  ggplot(aes(x = room_type_reserved, y = ratio, fill = family_status)) +
  geom_col(position = "fill") +
  labs(
    title = "Family Share by Room Type",
    x = "Room type",
    y = "Share of bookings",
    fill = "Customer type"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_family_room)
ggsave("outputs/family_share_by_room_type.png", p_family_room, width = 8, height = 5)

p_family2_room <- hotel %>%
  count(room_type_reserved, family_size_group) %>%
  group_by(room_type_reserved) %>%
  mutate(ratio = n / sum(n)) %>%
  ggplot(aes(x = room_type_reserved, y = ratio, fill = family_size_group)) +
  geom_col(position = "fill") +
  labs(
    title = "Share of Families with 2+ Children by Room Type",
    x = "Room type",
    y = "Share of bookings",
    fill = "Customer group"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_family2_room)
ggsave("outputs/families_2plus_children_by_room_type.png", p_family2_room, width = 8, height = 5)

# ---- 7. Visualization: booking timing and channel ----

year_df <- as.data.frame(year_counts)
colnames(year_df) <- c("arrival_year", "count")

p_year <- ggplot(year_df, aes(x = arrival_year, y = count)) +
  geom_col() +
  labs(
    title = "Bookings by Arrival Year",
    x = "Arrival year",
    y = "Number of bookings"
  ) +
  theme_minimal()

print(p_year)
ggsave("outputs/bookings_by_arrival_year.png", p_year, width = 7, height = 5)

month_df <- as.data.frame(month_counts)
colnames(month_df) <- c("arrival_month", "count")

p_month <- ggplot(month_df, aes(x = arrival_month, y = count)) +
  geom_col() +
  labs(
    title = "Bookings by Arrival Month",
    x = "Arrival month",
    y = "Number of bookings"
  ) +
  theme_minimal()

print(p_month)
ggsave("outputs/bookings_by_arrival_month.png", p_month, width = 8, height = 5)

segment_df <- as.data.frame(segment_counts)
colnames(segment_df) <- c("market_segment", "count")

p_segment <- ggplot(segment_df, aes(x = market_segment, y = count)) +
  geom_col() +
  labs(
    title = "Bookings by Market Segment",
    x = "Market segment",
    y = "Number of bookings"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_segment)
ggsave("outputs/bookings_by_market_segment.png", p_segment, width = 8, height = 5)

# ---- 8. Cancellation behavior ----

cancel_by_repeated <- hotel %>%
  group_by(repeated_guest_label) %>%
  summarise(
    bookings = n(),
    cancellations = sum(booking_status == "Canceled", na.rm = TRUE),
    cancellation_rate = cancellations / bookings,
    .groups = "drop"
  )

print("Cancellation rate by repeated guest status:")
print(cancel_by_repeated)

p_cancel_repeated <- ggplot(cancel_by_repeated, aes(x = repeated_guest_label, y = cancellation_rate)) +
  geom_col() +
  labs(
    title = "Cancellation Rate by Repeated Guest Status",
    x = "Guest type",
    y = "Cancellation rate"
  ) +
  theme_minimal()

print(p_cancel_repeated)
ggsave("outputs/cancellation_rate_by_repeated_guest.png", p_cancel_repeated, width = 7, height = 5)

cancel_by_segment <- hotel %>%
  group_by(market_segment_type) %>%
  summarise(
    bookings = n(),
    cancellations = sum(booking_status == "Canceled", na.rm = TRUE),
    cancellation_rate = cancellations / bookings,
    .groups = "drop"
  ) %>%
  arrange(desc(cancellation_rate))

print("Cancellation rate by market segment:")
print(cancel_by_segment)

p_cancel_segment <- ggplot(cancel_by_segment, aes(x = market_segment_type, y = cancellation_rate)) +
  geom_col() +
  labs(
    title = "Cancellation Rate by Market Segment",
    x = "Market segment",
    y = "Cancellation rate"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_cancel_segment)
ggsave("outputs/cancellation_rate_by_market_segment.png", p_cancel_segment, width = 8, height = 5)

# Chi-square tests for cancellation-related group differences.
repeated_cancel_table <- table(hotel$repeated_guest_label, hotel$booking_status)
segment_cancel_table <- table(hotel$market_segment_type, hotel$booking_status)

print("Chi-square test: repeated guest status vs. booking status")
print(chisq.test(repeated_cancel_table))

print("Chi-square test: market segment vs. booking status")
print(chisq.test(segment_cancel_table))

# ---- 9. Meal plan analysis ----

meal_df <- as.data.frame(meal_plan_counts)
colnames(meal_df) <- c("meal_plan", "count")

p_meal <- ggplot(meal_df, aes(x = meal_plan, y = count)) +
  geom_col() +
  labs(
    title = "Bookings by Meal Plan",
    x = "Meal plan",
    y = "Number of bookings"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_meal)
ggsave("outputs/bookings_by_meal_plan.png", p_meal, width = 8, height = 5)

p_meal_family <- hotel %>%
  count(type_of_meal_plan, family_status) %>%
  group_by(type_of_meal_plan) %>%
  mutate(ratio = n / sum(n)) %>%
  ggplot(aes(x = type_of_meal_plan, y = ratio, fill = family_status)) +
  geom_col(position = "fill") +
  labs(
    title = "Family Share by Meal Plan",
    x = "Meal plan",
    y = "Share of bookings",
    fill = "Customer type"
  ) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

print(p_meal_family)
ggsave("outputs/family_share_by_meal_plan.png", p_meal_family, width = 8, height = 5)

# ---- 10. Revenue-related analysis ----

price_by_guest <- hotel_revenue %>%
  group_by(repeated_guest_label) %>%
  summarise(
    bookings = n(),
    avg_price = mean(avg_price_per_room, na.rm = TRUE),
    median_price = median(avg_price_per_room, na.rm = TRUE),
    .groups = "drop"
  )

print("Room price by repeated guest status:")
print(price_by_guest)

p_price_guest <- ggplot(hotel_revenue, aes(x = repeated_guest_label, y = avg_price_per_room)) +
  geom_boxplot() +
  labs(
    title = "Room Price Distribution by Repeated Guest Status",
    x = "Guest type",
    y = "Average price per room"
  ) +
  theme_minimal()

print(p_price_guest)
ggsave("outputs/room_price_by_repeated_guest.png", p_price_guest, width = 7, height = 5)

# Non-parametric test is used because room prices and lead times are often skewed.
print("Wilcoxon rank-sum test: room price by repeated guest status")
print(wilcox.test(avg_price_per_room ~ repeated_guest_label, data = hotel_revenue))

p_lead_price <- ggplot(hotel_paid, aes(x = lead_time, y = avg_price_per_room)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(
    title = "Lead Time and Average Room Price",
    x = "Lead time",
    y = "Average price per room"
  ) +
  theme_minimal()

print(p_lead_price)
ggsave("outputs/lead_time_vs_room_price.png", p_lead_price, width = 8, height = 5)

print("Spearman correlation test: lead time and average room price")
print(cor.test(hotel_paid$lead_time, hotel_paid$avg_price_per_room, method = "spearman"))

lead_price_model <- lm(avg_price_per_room ~ lead_time, data = hotel_paid)

print("Linear regression: average room price predicted by lead time")
print(summary(lead_price_model))

# ---- 11. Key interpretation notes ----

cat("\nKey interpretation notes:\n")
cat("- Family customers and families with 2+ children show different room-type preferences.\n")
cat("- Online bookings account for a large share of reservations, making channel strategy important.\n")
cat("- Repeated guests can be compared with non-repeated guests in terms of cancellation behavior and room price.\n")
cat("- Lead time and average room price should be interpreted cautiously because the relationship is likely weak and affected by skewed distributions.\n")
