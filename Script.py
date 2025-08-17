import yfinance as yf
import pandas as pd
import os

# Output folder
output_folder = "T:/GitHub/Financial report/Stock_Analysis/data"
os.makedirs(output_folder, exist_ok=True)

# Stocks list
stocks = {
    "MSFT": "Microsoft",
    "AAPL": "Apple",
    "GOOG": "Google"
}

# Date range
start_date = "2015-01-01"
end_date = "2025-01-01"

for ticker, name in stocks.items():
    print(f"📥 Downloading {name} ({ticker}) data...")
    
    # Download data
    df = yf.download(ticker, start=start_date, end=end_date)
    
    # Reset index so Date becomes a column
    df.reset_index(inplace=True)
    
    # Save to CSV
    file_path = os.path.join(output_folder, f"{ticker}_stock.csv")
    df.to_csv(file_path, index=False)
    
    print(f"✅ {name} data saved to {file_path}")

print("🎉 All stock data downloaded and saved as CSV.")
