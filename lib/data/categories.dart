import '../models/category.dart';
import '../models/user_profile.dart';

/// All categories and cards in the app.
///
/// To add a card, add a line to a category below and put its image in
/// `assets/images/`. To add a category, add a new [Category] to
/// [allCategories].

const _img = 'assets/images';

/// Builds cards whose sentences all follow the same pattern, e.g.
/// "I want to go to" + label.
List<CardItem> _cards(
  String yesPrefix,
  String noPrefix,
  List<(String label, String image)> items,
) {
  return [
    for (final (label, image) in items)
      CardItem(
        label: label,
        image: '$_img/$image',
        yes: '$yesPrefix $label',
        no: '$noPrefix $label',
      ),
  ];
}

/// The Periods category is only shown to girls older than 10.
bool showsPeriods(UserProfile profile) => profile.age > 10 && profile.isFemale;

final List<Category> allCategories = [
  Category(
    label: 'Urgency',
    title: 'Urgent needs',
    image: '$_img/urgent.png',
    yes: 'I have Urgency',
    no: 'I have no Urgency',
    items: const [
      CardItem(
        label: 'Pee',
        image: '$_img/pee.jpeg',
        yes: 'I want to pee',
        no: "I don't want to pee",
      ),
      CardItem(
        label: 'Thirsty',
        image: '$_img/thirsty.png',
        yes: 'I am feeling thirsty',
        no: 'I am not feeling thirsty',
      ),
      CardItem(
        label: 'Hungry',
        image: '$_img/hungry.png',
        yes: 'I am hungry',
        no: 'I am not hungry',
      ),
      CardItem(
        label: 'Fever',
        image: '$_img/fever.png',
        yes: 'I have fever',
        no: "I don't have fever",
      ),
      CardItem(
        label: 'Stomach ache',
        image: '$_img/stomach_ache.png',
        yes: 'I have stomach ache',
        no: "I don't have stomach ache",
      ),
    ],
  ),
  Category(
    label: 'Food',
    title: 'Food',
    image: '$_img/food.png',
    yes: 'I want Food',
    no: "I don't want Food",
    items: _cards('I want', "I don't want", [
      ('Juice', 'juice.png'),
      ('Snacks', 'snacks.png'),
      ('Vegetables', 'vegetable.png'),
      ('Fruits', 'fruits.png'),
    ]),
  ),
  Category(
    label: 'Activity',
    title: 'Activity',
    image: '$_img/activity.png',
    yes: 'I want to do Activity',
    no: "I don't want to do Activity",
    items: _cards('I want to', "I don't want to", [
      ('Bath', 'bath.png'),
      ('Brush', 'brush.png'),
      ('Eat', 'eat.png'),
      ('Drink water', 'drink_water.png'),
      ('Play', 'play.png'),
      ('Sleep', 'sleep.png'),
    ]),
  ),
  Category(
    label: 'Family',
    title: 'Family',
    image: '$_img/family.png',
    yes: 'I want Family',
    no: "I don't want Family",
    items: _cards('I want to be with my', "I don't want to be with my", [
      ('Father', 'boyfather.png'),
      ('Mother', 'girlmother.png'),
      ('Grandmother', 'grandmother.png'),
      ('Grandfather', 'grandfather.png'),
      ('Brother', 'brother.png'),
      ('Sister', 'sister.png'),
    ]),
  ),
  Category(
    label: 'Places',
    title: 'Places',
    image: '$_img/places.png',
    yes: 'I want to go to Places',
    no: "I don't want to go to Places",
    items: _cards('I want to go to', "I don't want to go to", [
      ('Hospital', 'hospital.png'),
      ('School', 'school.png'),
      ('Station', 'station.png'),
      ('Airport', 'airport.png'),
      ('Mall', 'mall.png'),
      ('Temple', 'temple.png'),
      ('Bank', 'bank.png'),
      ('Hotel', 'hotel.png'),
    ]),
  ),
  Category(
    label: 'Feelings',
    title: 'Feelings',
    image: '$_img/feelings.png',
    yes: 'I have Feelings',
    no: "I don't have Feelings",
    items: _cards('I am', 'I am not', [
      ('Happy', 'happy.png'),
      ('Sad', 'sad.png'),
      ('Angry', 'angry.png'),
      ('Disgusted', 'disgusted.png'),
      ('Excited', 'excited.png'),
    ]),
  ),
  Category(
    label: 'Rooms',
    title: 'Rooms',
    image: '$_img/rooms.png',
    yes: 'I want to go to Rooms',
    no: "I don't want to go to Rooms",
    items: _cards('I want to go to', "I don't want to go to", [
      ('Living room', 'livingroom.png'),
      ('Bedroom', 'bedroom.png'),
      ('Toilet', 'toilet.png'),
      ('Dining room', 'diningroom.png'),
      ('Bathroom', 'bathroom.png'),
      ('Kitchen', 'kitchen.png'),
    ]),
  ),
  Category(
    label: 'Colors',
    title: 'Colors',
    image: '$_img/colors.png',
    yes: 'I want Colors',
    no: "I don't want Colors",
    items: _cards('I want', "I don't want", [
      ('Red', 'red.png'),
      ('Blue', 'blue.png'),
      ('Yellow', 'yellow.png'),
      ('Green', 'green.png'),
      ('Orange', 'orange.png'),
      ('Pink', 'pink.png'),
    ]),
  ),
  Category(
    label: 'Vehicle',
    title: 'Vehicle',
    image: '$_img/vehicle.png',
    yes: 'I want to go in Vehicle',
    no: "I don't want to go in Vehicle",
    items: _cards('I want to go in', "I don't want to go in", [
      ('Bus', 'bus.png'),
      ('Van', 'van.png'),
      ('Bike', 'bike.png'),
      ('Cycle', 'cycle.png'),
      ('Train', 'train.png'),
      ('Metro', 'metro.png'),
    ]),
  ),
  Category(
    label: 'Sense',
    title: 'Senses',
    image: '$_img/senses.jpeg',
    yes: 'I want to Sense',
    no: "I don't want to Sense",
    items: _cards('I want to', "I don't want to", [
      ('Touch', 'touch.png'),
      ('Smell', 'smell.png'),
      ('Look', 'look.png'),
      ('Hear', 'hear.png'),
    ]),
  ),
  Category(
    label: 'Helpers',
    title: 'Helpers',
    image: '$_img/communityhelpers.png',
    yes: 'I want Helpers',
    no: "I don't want Helpers",
    items: _cards('I want', "I don't want", [
      ('Teacher', 'teacher.png'),
      ('Doctor', 'doctor.png'),
      ('Police', 'police.png'),
    ]),
  ),
  const Category(
    label: 'Periods',
    title: 'Periods',
    image: '$_img/periods.png',
    yes: 'I have Periods',
    no: "I don't have Periods",
    isVisibleFor: showsPeriods,
    items: [
      CardItem(
        label: 'Pad',
        image: '$_img/pad.png',
        yes: 'I need a pad',
        no: "I don't need a pad",
      ),
      CardItem(
        label: 'Tampon',
        image: '$_img/tampon.png',
        yes: 'I need a tampon',
        no: "I don't need a tampon",
      ),
      CardItem(
        label: 'Cramps',
        image: '$_img/cramps.png',
        yes: 'I have cramps',
        no: "I don't have cramps",
      ),
      CardItem(
        label: 'Hot water bag',
        image: '$_img/hotwaterbag.png',
        yes: 'I want a hot water bag',
        no: "I don't want a hot water bag",
      ),
    ],
  ),
];

/// The categories shown on the home screen for this child.
List<Category> categoriesFor(UserProfile profile) =>
    allCategories.where((c) => c.visibleFor(profile)).toList();
