# Data Deserts are not Random

A VVN Insight examining **data availability** across US counties (2008–2022),
combining a merged multi-source county panel (FCC broadband, ACS, CDC PLACES,
County Health Rankings, and related sources) to show that missing data is not
spread evenly across geography — it clusters, and rural counties are
systematically more affected.

## Folder structure

```
05_vvn_insights/
├── data_availability_dashboard.html   # standalone interactive dashboard (embedded in index.qmd)
├── figures/                           # exported figures
│   ├── 01_missingness_hist.png
│   └── 02_missingness_by_rural.png
├── data/
│   └── outcome/
│       ├── _temp/
│       │   └── merged_panel_2008_2024.dta   # merged county-year panel (Stata, not committed — see .gitignore)
│       └── county_missingness.csv           # processed: one row per county
└── programs/
    ├── index.qmd                 # the insight (Quarto -> index.html)
    ├── styles.scss                # VVN brand theme
    ├── analysis.R                 # county-level missingness + VVN figures
    ├── 01_variable_coverage.R     # variable x year coverage summary
    └── 02_county_coverage.R       # county x year coverage summary
```

## Data

**Merged panel (already built)** — `data/outcome/_temp/merged_panel_2008_2024.dta`,
one row per county-year (`fips`, `year`), built via a separate Stata pipeline
(`cl_04_merge_panel.do`) from FCC, ACS, CDC PLACES, County Health Rankings, and
related sources. Includes `rural_bin`, a time-invariant RUCC-based rurality
flag.

**Dashboard data** — `data_availability_dashboard.html` is a standalone,
pre-built variable x year coverage dashboard, embedded directly into
`index.qmd` via iframe.

Geospatial data are **not used** in this version.

## Sources

- FCC broadband deployment data
- American Community Survey (ACS)
- CDC PLACES
- County Health Rankings & Roadmaps
- USDA Rural-Urban Continuum Codes (RUCC), via `rural_bin`
