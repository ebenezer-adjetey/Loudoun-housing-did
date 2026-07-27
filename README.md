# Data Center Expansion and Housing Prices in Loudoun County, VA

A difference-in-differences analysis of whether data center growth in Loudoun County, Virginia affected local home values, using 25 years of Zillow Home Value Index (ZHVI) data.

## Question
Loudoun County is the largest data center hub in the world ("Data Center Alley"). Did that expansion push local home values up faster than in comparable nearby counties?

## Method
- **Data:** Monthly Zillow ZHVI, 2000-2025, for Loudoun (treated) and two control counties, Fauquier and Clarke.
- **Design:** Difference-in-differences, with January 2014 as the treatment date (the year Loudoun streamlined data center standards and permitting roughly doubled).
- **Model:** OLS on log home values, with treated, post, and their interaction. The interaction term is the DiD estimate.

## Key Finding
The difference-in-differences estimate was **-0.147** and statistically significant (p < 0.001). After the 2014 acceleration in data center development, Loudoun's home values grew about **15% less** than the control counties in percentage terms, despite remaining higher in absolute dollar levels.

This suggests the relationship between data center expansion and relative home-price growth is weaker than a simple levels comparison would imply.

## Limitations and Next Steps
- Formally test the parallel-trends assumption.
- Add county and time fixed effects.
- Build an event-study version to trace the effect year by year.

## Files
- `analysis.R` — full analysis pipeline (load, clean, reshape, plot, regress)
- `figure1_levels.png` — home value levels across the three counties
- `figure2_indexed.png` — indexed growth (Jan 2015 = 100), Loudoun vs control

## Data Source
Zillow Research, ZHVI county time series: https://www.zillow.com/research/data/

