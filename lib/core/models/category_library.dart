class CategoryLibrary {
  static const List<String> incomeCategories = [
    'Salary', 'Wages', 'Overtime', 'Bonus', 'Business Sales', 'Business Profit',
    'Commission', 'Freelance', 'Consulting', 'Gig Work', 'Agriculture',
    'Livestock', 'Fisheries', 'House Rent', 'Land Rent', 'Commercial Rent',
    'FDR Interest', 'Dividends', 'Bonds', 'Funds', 'Pension', 'Allowances',
    'Social Benefits', 'Royalties', 'Content Creation', 'Licensing', 'Gifts',
    'Remittance', 'Scholarships', 'Refunds', 'Asset Sales', 'Other Income'
  ];

  static const List<String> expenseCategories = [
    'House Rent', 'Mortgage', 'Maintenance', 'Groceries', 'Meals', 'Restaurants',
    'Electricity', 'Gas', 'Water', 'Internet', 'Mobile', 'Telephone', 'Fuel',
    'Bus', 'Train', 'Taxi', 'Transport Maintenance', 'Medicine', 'Doctor',
    'Hospital', 'Children', 'Parents', 'Household Support', 'Tuition', 'Books',
    'Courses', 'Loan Instalments', 'Interest', 'Bank Charges', 'Insurance',
    'Clothing', 'Grooming', 'Entertainment', 'Electronics', 'Furniture',
    'Subscriptions', 'Income Tax', 'Property Tax', 'Travel', 'Donations',
    'Gifts', 'Miscellaneous'
  ];

  // Categories considered discretionary for unnecessary expense rules
  static const List<String> discretionaryCategories = [
    'Restaurants', 'Entertainment', 'Electronics', 'Subscriptions',
    'Grooming', 'Clothing', 'Taxi', 'Gifts', 'Travel', 'Miscellaneous'
  ];

  static const List<String> accounts = [
    'Cash', 'Bank', 'Mobile Wallet', 'Savings', 'Other'
  ];
}