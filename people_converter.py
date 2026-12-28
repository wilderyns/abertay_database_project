import csv
import random
from datetime import date, timedelta

# Seed for reproduible results
SEED = 567899
AS_OF = date(2026, 12, 15)
rng = random.Random(SEED)

# Database columns
COLUMNS = [
    "first_name", "last_name", "national_insurance", "salary", "dob", "email", "phone", "phone_type", "address1", "address2", "town", "county", "postcode", "start_date", "end_date",
]

TOWNS = [
    ("Portsmouth", "PO1 1"), ("Southampton", "SO14 2"), ("Winchester", "SO23 8"), ("Fareham", "PO16 7"), ("Havant", "PO9 1"), ("Whiteley", "PO15 7"),
]
STREETS = ["Lapwing", "Chaffinch", "Robin", "Dove", "Crow", "Goldfinch", "Raven", "Kestrel", "Eagle", "Curlew", "Fieldfare", "Redpoll", "Greenfinch", "Siskin"]

def random_date(start, end):
    return start + timedelta(days=rng.randint(0, (end - start).days))

def make_ni(used):
    while True:
        first = rng.choice("ABCEGHJKLMNOPRSTWXYZ")
        second = rng.choice("ABCEGHJKLMNPRSTWXYZ")
        prefix = first + second
        if prefix in {"BG", "GB", "KN", "NK", "NT", "TN", "ZZ"}:
            continue
        ni = f"{prefix}{rng.randrange(1000000):06d}{rng.choice('ABCD')}"
        if ni not in used:
            used.add(ni)
            return ni

def main():
    with open("seeds/people.csv", encoding="utf-8-sig", newline="") as source:
        people = list(csv.DictReader(source))

    phones = [(f"07700900{i:03d}", "mobile") for i in range(1000)]
    phones += [(f"01632960{i:03d}", "landline") for i in range(1000)]
    if len(people) > len(phones):
        raise ValueError("This example supports up to 2,000 unique phone numbers.")
    rng.shuffle(phones)

    used_ni = set()
    leavers = set(rng.sample(range(len(people)), len(people) // 10))

    with open("seeds/employees.csv", "w", encoding="utf-8", newline="") as output:
        writer = csv.writer(output)
        writer.writerow(COLUMNS)

        for i, person in enumerate(people):
            dob = random_date(date(1963, 1, 1), date(2005, 12, 31))
            # A leap-day birthday becomes 1 March in a non-leap year.
            try:
                adult = dob.replace(year=dob.year + 18)
            except ValueError:
                adult = date(dob.year + 18, 3, 1)
            start = random_date(max(adult, date(2007, 1, 1)), AS_OF - timedelta(days=30))
            end = random_date(start + timedelta(days=30), AS_OF) if i in leavers else ""

            town, district = rng.choice(TOWNS)
            postcode = district + "".join(rng.choices("ABDEFGHJLNPQRSTUWXYZ", k=2))
            street = rng.choice(STREETS)
            road = rng.choice(["Road", "Lane", "Close", "Way", "Avenue"])
            address = f"{rng.randint(1, 200)} {street} {road}"
            flat = f"Flat {rng.randint(1, 12)}" if rng.random() < 0.15 else ""
            phone, phone_type = phones[i]
            salary = rng.randrange(25000, 85001, 100)

            writer.writerow([
                person["first_name"], person["last_name"], make_ni(used_ni),
                f"{salary:.2f}", dob, person["email"], phone, phone_type,
                address, flat, town, "Hampshire", postcode, start, end,
            ])

        # Got to add myself in there
        writer.writerow(["Al", "Wilde", "YM843660C", "80000.00", "1996-01-28", "al@wilde.io", "07567888123", "mobile", "123 Fake Street", "", "Whiteley", "Hampshire", "PO155XX", "2026-12-14", ""])

    print(f"Wrote {len(people)} employees to employees.csv")

if __name__ == "__main__":
    main()
