// daily eco tips that show up on the home screen
// these rotate so users see something fresh each day

class EcoTip {
  final String id;
  final String title;
  final String body;
  final String category;
  final String icon;

  const EcoTip({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.icon,
  });
}

// hardcoded tip bank - could pull from an API later
// but for now this gives us a good variety
class EcoTipBank {
  static const List<EcoTip> tips = [
    EcoTip(
      id: 'tip_1',
      title: 'Shorter Showers Save More Than You Think',
      body: 'Cutting your shower by just 2 minutes saves about 40 litres of water and reduces the energy needed to heat it. Over a year, that adds up to significant savings.',
      category: 'energy',
      icon: '🚿',
    ),
    EcoTip(
      id: 'tip_2',
      title: 'Meatless Mondays Really Work',
      body: 'Skipping meat one day a week can save roughly 340 kg of CO2 per year. Its one of the simplest dietary changes with the biggest environmental impact.',
      category: 'food',
      icon: '🥦',
    ),
    EcoTip(
      id: 'tip_3',
      title: 'Unplug Your Chargers',
      body: 'Phone and laptop chargers draw power even when nothing is connected. Unplugging them when not in use can save 5-10% on your electricity bill.',
      category: 'energy',
      icon: '🔌',
    ),
    EcoTip(
      id: 'tip_4',
      title: 'Walk or Bike for Short Trips',
      body: 'About 40% of car trips are under 3 km. Walking or cycling these short distances produces zero emissions and is often faster than driving when you factor in parking.',
      category: 'transport',
      icon: '🚶',
    ),
    EcoTip(
      id: 'tip_5',
      title: 'Buy Second-Hand First',
      body: 'The fashion industry produces 10% of global carbon emissions. Buying second-hand extends the life of clothing and avoids the emissions from manufacturing new items.',
      category: 'shopping',
      icon: '👗',
    ),
    EcoTip(
      id: 'tip_6',
      title: 'Lower Your Thermostat by 1 Degree',
      body: 'Reducing your heating by just 1 degree can cut your heating bill by about 10% and save around 300 kg of CO2 per year.',
      category: 'energy',
      icon: '🌡️',
    ),
    EcoTip(
      id: 'tip_7',
      title: 'Batch Your Errands',
      body: 'Combining multiple errands into one trip reduces the total distance driven. Planning your route efficiently can cut fuel consumption by 20-30%.',
      category: 'transport',
      icon: '📋',
    ),
    EcoTip(
      id: 'tip_8',
      title: 'Cook in Batches',
      body: 'Batch cooking uses the oven once for multiple meals instead of heating it up separately each day. It saves energy and reduces food waste from forgotten leftovers.',
      category: 'food',
      icon: '🍲',
    ),
    EcoTip(
      id: 'tip_9',
      title: 'Use a Reusable Water Bottle',
      body: 'Plastic bottles require oil to produce and most end up in landfills. A reusable bottle pays for its environmental cost in about 2 weeks of regular use.',
      category: 'lifestyle',
      icon: '🧴',
    ),
    EcoTip(
      id: 'tip_10',
      title: 'Air-Dry Your Clothes',
      body: 'Tumble dryers are one of the most energy-hungry household appliances. Air-drying your clothes can save around 150 kg of CO2 per year.',
      category: 'energy',
      icon: '👕',
    ),
    EcoTip(
      id: 'tip_11',
      title: 'Reduce Food Waste',
      body: 'About a third of all food produced globally is wasted. Planning meals and using leftovers creatively prevents both waste and the emissions from food decomposing in landfills.',
      category: 'food',
      icon: '🗑️',
    ),
    EcoTip(
      id: 'tip_12',
      title: 'Choose LED Bulbs',
      body: 'LED bulbs use 75% less energy than incandescent ones and last 25 times longer. Switching all your bulbs could save 200+ kg of CO2 annually.',
      category: 'energy',
      icon: '💡',
    ),
    EcoTip(
      id: 'tip_13',
      title: 'Take Public Transit When Possible',
      body: 'A full bus replaces around 40 cars on the road. Even if its not perfectly convenient, using public transit for your commute massively cuts per-person emissions.',
      category: 'transport',
      icon: '🚍',
    ),
    EcoTip(
      id: 'tip_14',
      title: 'Start Composting',
      body: 'Composting food scraps diverts waste from landfills where it would produce methane, a greenhouse gas 25x more potent than CO2. Plus you get free fertilizer.',
      category: 'lifestyle',
      icon: '🪱',
    ),
  ];

  // get the tip for today based on the day of the year
  // simple approach - just cycle through the list
  static EcoTip getTipOfTheDay() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return tips[dayOfYear % tips.length];
  }

  // get a random tip from a specific category
  static EcoTip? getTipByCategory(String category) {
    final categoryTips = tips.where((t) => t.category == category).toList();
    if (categoryTips.isEmpty) return null;
    final index = DateTime.now().millisecond % categoryTips.length;
    return categoryTips[index];
  }
}
