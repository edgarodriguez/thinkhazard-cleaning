# READ Thinkhazard! Rank

## Load required libraries
library(readxl)     
library(dplyr)      
library(data.table)  

## === Configuration ===
file_url <- "https://datacatalogfiles.worldbank.org/ddh-published/0060151/1/DR0084258/ThinkHazard!_ranks.xlsx"
temp_file <- tempfile(fileext = ".xlsx")   # temporary local copy

## === Download the Excel file ===
download.file(file_url, destfile = temp_file, mode = "wb")

## === Get sheet names ===
sheet_names <- c("TH_ADM2_FL", "TH_ADM2_CF", "TH_ADM2_CY", "TH_ADM2_EQ",
                 "TH_ADM2_LS","TH_ADM2_DG","TH_ADM2_EH","TH_ADM2_DG",
                 "TH_ADM2_EH","TH_ADM2_VA","TH_ADM2_WF")  # specify the worksheets you want to read

output_path <- "./input/climate/thinkhazard/BRA_ThinkHazard_ranks.csv"  # output file path

## === Processing ===
### Read each sheet, add sheet name, and filter for Brazil
dfs <- lapply(sheet_names, function(sheet) {
  df <- read_excel(temp_file, sheet = sheet)
  df <- df %>%
    mutate(
      HAZARD = case_when(            # map hazard codes to full names
        HAZARD == "FL" ~ "River Flood",
        HAZARD == "UR" ~ "Urban Flood",
        HAZARD == "CF" ~ "Coastal Flood",
        HAZARD == "LS" ~ "Landslide",
        HAZARD == "EQ" ~ "Earthquake",
        HAZARD == "TS" ~ "Tsunami",
        HAZARD == "VA" ~ "Volcano",
        HAZARD == "CY" ~ "Cyclone",
        HAZARD == "DG" ~ "Water Scarcity",
        HAZARD == "EH" ~ "Extreme Heat",
        HAZARD == "WF" ~ "Wildfires",
        TRUE ~ HAZARD                 # keep as-is if not matched
      )) %>%
      HAZARD_RANK = case_when(            # map hazard rank codes to full names
        HAZARD_RANK == "VLO" ~ "Very Low",
        HAZARD == "LOW" ~ "Low",
        HAZARD == "MED" ~ "Medium",
        HAZARD == "HIG" ~ "High",
        TRUE ~ HAZARD_RANK                 # keep as-is if not matched
      )  %>%
    filter(ADM0_NAME == "Brazil")         # filter only Brazil rows  

  return(df)
})

# Combine all sheets into one data frame
merged_df <- bind_rows(dfs)

# Save to CSV using fwrite for speed
fwrite(merged_df, output_path)

# Print summary
cat("✅ Data successfully merged and saved to:", output_path, "\n")
