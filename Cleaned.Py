import pandas as pd
import os

# Folder where raw data is stored
input_folder = "T:/GitHub/Financial report/Stock_Analysis/data"
# Folder to save cleaned data
output_folder = "T:/GitHub/Financial report/Stock_Analysis/cleaned_data"
os.makedirs(output_folder, exist_ok=True)

# List of stocks
stocks = ["MSFT", "AAPL", "GOOG"]

for ticker in stocks:
    file_path = os.path.join(input_folder, f"{ticker}_stock.csv")
    print(f"📥 Loading {ticker} data...")
    
    # Load CSV
    df = pd.read_csv(file_path)
    
    # Convert Date to datetime
    df['Date'] = pd.to_datetime(df['Date'])
    
    # Sort by Date
    df.sort_values('Date', inplace=True)
    
    # Reset index
    df.reset_index(drop=True, inplace=True)
    
    # Handle missing values (drop or fill with previous value)
    df.fillna(method='ffill', inplace=True)  # forward fill
    df.dropna(inplace=True)  # just in case
    
    # Save cleaned CSV
    cleaned_file_path = os.path.join(output_folder, f"{ticker}_cleaned.csv")
    df.to_csv(cleaned_file_path, index=False)
    
    print(f"✅ Cleaned data saved to {cleaned_file_path}")

print("🎉 All stock data cleaned and saved!")
