# Hotel Booking Behavior and Revenue Insights Analysis

## Overview

This project analyzes hotel reservation data to understand customer behavior, room preferences, cancellation patterns, and revenue-related booking characteristics.

The analysis focuses on exploratory data visualization and basic statistical validation using R. The goal is to identify practical business insights that can support hotel revenue management, customer segmentation, and marketing strategy.

## Business Problem

Hotels need to understand how different customer groups behave in order to improve occupancy, reduce cancellations, and increase revenue.

This project explores questions such as:

- Which room types are most preferred by different customer groups?
- Do family customers show different booking patterns from non-family customers?
- Which booking channels are associated with higher cancellation risk?
- How do repeated guests differ from non-repeated guests?
- Is there a relationship between lead time and average room price?

By answering these questions, hotels can make more informed decisions about pricing, customer targeting, booking channel strategy, and loyalty programs.

## Methods

The analysis was conducted in R and includes the following steps:

1. **Data Loading and Preparation**
   - Loaded hotel reservation data
   - Cleaned selected variables for analysis
   - Created customer segment variables such as family and non-family customers

2. **Exploratory Data Analysis**
   - Analyzed customer composition by adults and children
   - Examined room type preferences
   - Explored booking distribution by year, month, and market segment
   - Reviewed repeated guest and previous cancellation patterns

3. **Data Visualization**
   - Created bar charts, ratio plots, pie charts, and scatter plots
   - Visualized customer segments, room preferences, booking channels, cancellations, and pricing patterns

4. **Statistical Validation**
   - Compared cancellation behavior across booking channels
   - Compared average room price between repeated and non-repeated guests
   - Tested the relationship between lead time and average room price using correlation and regression analysis

5. **Business Insight Generation**
   - Interpreted the results from a hotel revenue and marketing perspective
   - Suggested potential strategies related to direct booking, loyalty programs, and customer segmentation

## Key Findings

- Online bookings accounted for a large share of total reservations, indicating the importance of digital booking channels.
- Family customers showed different room preferences compared to non-family customers, suggesting that room type strategy can be adjusted by customer segment.
- Repeated guests represented a relatively small portion of total customers, implying room for improvement in customer retention and loyalty programs.
- Booking channel analysis showed that cancellation behavior differs across segments, which can support more targeted cancellation management.
- Lead time and average room price showed a relationship that may be useful for pricing and revenue management decisions.

## Business Implications

Based on the analysis, hotels can consider the following strategies:

- Strengthen direct booking channels to reduce dependency on online travel agencies.
- Develop targeted promotions for family customers based on their room preferences.
- Improve loyalty programs to increase the proportion of repeated guests.
- Monitor high-cancellation booking segments and design policies to reduce cancellation risk.
- Use lead time information as one factor in room pricing and revenue management decisions.

## Tools

The project was implemented using R.

Main libraries used:

- `readxl`
- `dplyr`
- `ggplot2`
- `tidyr`

Main analysis techniques:

- Exploratory data analysis
- Customer segmentation
- Data visualization
- Cancellation rate comparison
- Correlation analysis
- Linear regression
- Business insight generation

## Repository Structure

```text
hotel-booking-revenue-analysis/
│
├── README.md
├── code/
│   └── hotel_booking_analysis.R
│
├── data/
│   └── hotel_reservations.csv
│
├── presentation/
│   └── hotel_booking_analysis.pdf
│
└── report/
    └── hotel_booking_analysis.pdf