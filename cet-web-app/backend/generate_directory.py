import pandas as pd
import json

print("Loading data files...")
colleges = pd.read_excel('data/Colleges_URL.xlsx')
cutoffs = pd.read_csv('data/merged_cutoff_2021_2025.csv')

print(f"Colleges: {len(colleges)} rows")
print(f"Cutoffs: {len(cutoffs)} rows")

# Build cutoff lookup by college_code
print("Building college directory...")
result = []

for _, row in colleges.iterrows():
    code = str(row['College Code']).strip()
    name = str(row['College Name']).strip()
    city = str(row['City']).strip()
    url  = str(row['URL']).strip() if pd.notna(row['URL']) else ''

    # Match cutoff rows for this college
    mask = cutoffs['college_code'].astype(str).str.strip() == code
    college_cutoffs = cutoffs[mask]

    # Get college type
    college_type = 'Unknown'
    if not college_cutoffs.empty:
        college_type = str(college_cutoffs['type'].iloc[0]).strip()

    # Build branches list
    branches = []
    if not college_cutoffs.empty:
        for branch_name, branch_group in college_cutoffs.groupby('branch_name'):
            # Get cutoff per year (GOPENH category preferred)
            gopenh = branch_group[branch_group['category'] == 'GOPENH']
            data_to_use = gopenh if not gopenh.empty else branch_group

            yearly = {}
            for _, br in data_to_use.iterrows():
                yr = int(br['year'])
                pct = float(br['closing_percentile'])
                if yr not in yearly or pct > yearly[yr]:
                    yearly[yr] = pct

            cutoff_list = [{'year': y, 'percentile': round(p, 2)} for y, p in sorted(yearly.items())]
            latest = cutoff_list[-1]['percentile'] if cutoff_list else 0.0

            branches.append({
                'branch_name': str(branch_name),
                'branch_code': str(branch_group['branch_code'].iloc[0]),
                'cutoffs': cutoff_list,
                'latest_cutoff': latest,
            })

        branches.sort(key=lambda x: x['latest_cutoff'], reverse=True)

    # Historical cutoffs (max percentile per year across all branches)
    historical = {}
    if not college_cutoffs.empty:
        for _, cr in college_cutoffs[college_cutoffs['category'] == 'GOPENH'].iterrows():
            yr = int(cr['year'])
            pct = float(cr['closing_percentile'])
            if yr not in historical or pct > historical[yr]:
                historical[yr] = pct

    historical_list = [{'year': y, 'percentile': round(p, 2)} for y, p in sorted(historical.items())]
    latest_cutoff = historical_list[-1]['percentile'] if historical_list else 0.0

    result.append({
        'College Code': code,
        'College Name': name,
        'City': city,
        'URL': url,
        'type': college_type,
        'branches': branches,
        'branch_count': len(branches),
        'historical_cutoffs': historical_list,
        'display_cutoff': latest_cutoff,
        'has_cutoff': latest_cutoff > 0,
    })

# Get all cities
cities = sorted(set(r['City'] for r in result if r['City'] and r['City'] != 'nan'))

# Get all branches
all_branches = sorted(set(
    b['branch_name'] for r in result for b in r['branches']
))

output = {
    'colleges': result,
    'cities': cities,
    'branches': all_branches,
    'total': len(result),
}

output_path = 'data/colleges_directory.json'
with open(output_path, 'w', encoding='utf-8') as f:
    json.dump(output, f, ensure_ascii=False)

print(f"\n✅ Done! Generated {output_path}")
print(f"   Colleges: {len(result)}")
print(f"   Cities: {len(cities)}")
print(f"   Branches: {len(all_branches)}")
print(f"   File size: {round(__import__('os').path.getsize(output_path)/1024/1024, 2)} MB")

# Quick check
sample = result[0]
print(f"\nSample college: {sample['College Name']}")
print(f"  Branches: {sample['branch_count']}")
print(f"  Latest cutoff: {sample['display_cutoff']}")
print(f"  URL: {sample['URL']}")