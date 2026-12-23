import 'dart:ui';

import '../models/category_banner.dart';
import '../models/dish.dart';

/// Tabs on the home screen, in order. 'Popular' collects dishes from the rest.
final menuCategories = [for (final banner in categoryBanners) banner.category];

/// One for each tab. Each photo fades into its colour at the top.
const categoryBanners = [
  CategoryBanner(
    category: 'Popular',
    dishId: 'classic-smash',
    color: Color(0xFFFD8275),
  ),
  CategoryBanner(
    category: 'Burgers',
    dishId: 'crunch-chicken',
    color: Color(0xFFFFC94D),
  ),
  CategoryBanner(
    category: 'Chicken',
    dishId: 'chicken-basket',
    color: Color(0xFFFBCFC6),
  ),
  CategoryBanner(
    category: 'Noodles',
    dishId: 'herb-broth',
    color: Color(0xFFE3C39B),
  ),
  CategoryBanner(
    category: 'Pasta',
    dishId: 'basil-spaghetti',
    color: Color(0xFFDCD3E0),
  ),
  CategoryBanner(
    category: 'Pizza',
    dishId: 'rocket-parmesan',
    color: Color(0xFFFFB637),
  ),
  CategoryBanner(
    category: 'Salads',
    dishId: 'chilli-lime-salad',
    color: Color(0xFFCFE0A8),
  ),
  CategoryBanner(
    category: 'Dessert',
    dishId: 'pineapple',
    color: Color(0xFFFB8E9C),
  ),
];

const deliveryCents = 199;

List<Dish> dishesIn(String category) => [
  for (final dish in menu)
    if (category == 'Popular' ? dish.popular : dish.category == category) dish,
];

Dish dishById(String id) => menu.firstWhere((dish) => dish.id == id);

/// Sample menu for the fictional restaurant.
const menu = [
  Dish(
    id: 'classic-smash',
    name: 'Classic smash',
    summary: 'Beef, cheddar, house sauce',
    description:
        'A thin patty pressed hard on the grill until the edges crisp, with melted cheddar and a pile of fries.',
    ingredients: ['Beef', 'Cheddar', 'Tomato', 'Lettuce', 'House sauce', 'Bun'],
    category: 'Burgers',
    priceCents: 899,
    rating: 4.7,
    wait: '15–20 min',
    calories: 700,
    popular: true,
    optionTitle: 'Patties',
    options: [DishOption('Single'), DishOption('Double', extraCents: 250)],
    widePhoto: 'assets/banners/popular.jpg',
  ),
  Dish(
    id: 'crunch-chicken',
    name: 'Crunch chicken',
    summary: 'Fried chicken, cheese, pickles',
    description:
        'Crisp fried chicken under a slice of cheese, stacked with pickles, tomato and red onion.',
    ingredients: [
      'Chicken',
      'Cheese',
      'Pickles',
      'Tomato',
      'Red onion',
      'Sesame bun',
    ],
    category: 'Burgers',
    priceCents: 949,
    rating: 4.8,
    wait: '15–20 min',
    calories: 680,
    optionTitle: 'Spice',
    options: [DishOption('Mild'), DishOption('Hot')],
  ),
  Dish(
    id: 'tall-stack',
    name: 'Tall stack',
    summary: 'Beef, melted cheese, mushrooms',
    description:
        'A thick patty with melted cheese, red onion and plenty of greens, held together with a skewer.',
    ingredients: ['Beef', 'Cheese', 'Mushrooms', 'Red onion', 'Lettuce', 'Bun'],
    category: 'Burgers',
    priceCents: 1149,
    rating: 4.6,
    wait: '20–25 min',
    calories: 820,
    optionTitle: 'Patties',
    options: [DishOption('Single'), DishOption('Double', extraCents: 300)],
  ),
  Dish(
    id: 'burger-board',
    name: 'Burger board',
    summary: 'Cheeseburger, fries, two dips',
    description:
        'A seeded cheeseburger with a basket of fries, fresh slaw and two dips. Enough to share.',
    ingredients: ['Beef', 'Cheddar', 'Pickles', 'Tomato', 'Fries', 'Slaw'],
    category: 'Burgers',
    priceCents: 1399,
    rating: 4.7,
    wait: '20–25 min',
    calories: 1100,
  ),
  Dish(
    id: 'toasted-club',
    name: 'Toasted club',
    summary: 'Grilled bread, chicken, salad',
    description:
        'Grilled bread layered with chicken and salad, cut in half and served over leaves.',
    ingredients: ['Bread', 'Chicken', 'Lettuce', 'Tomato', 'Radish'],
    category: 'Burgers',
    priceCents: 849,
    rating: 4.5,
    wait: '10–15 min',
    calories: 520,
  ),
  Dish(
    id: 'chicken-basket',
    name: 'Chicken basket',
    summary: 'Crispy pieces, lettuce',
    description:
        'Craggy, golden fried chicken served hot in a basket on crisp lettuce.',
    ingredients: ['Chicken', 'Seasoned flour', 'Lettuce'],
    category: 'Chicken',
    priceCents: 999,
    rating: 4.9,
    wait: '25–35 min',
    calories: 550,
    popular: true,
    optionTitle: 'Size',
    options: [
      DishOption('Six pieces'),
      DishOption('Ten pieces', extraCents: 400),
    ],
  ),
  Dish(
    id: 'wings-and-rice',
    name: 'Wings and rice',
    summary: 'Spiced wings, jasmine rice',
    description:
        'Spiced fried wings around a mound of jasmine rice, with cool cucumber on the side.',
    ingredients: ['Chicken wings', 'Jasmine rice', 'Cucumber', 'Spices'],
    category: 'Chicken',
    priceCents: 1049,
    rating: 4.8,
    wait: '25–30 min',
    calories: 720,
    optionTitle: 'Spice',
    options: [DishOption('Mild'), DishOption('Hot')],
  ),
  Dish(
    id: 'crispy-fillet',
    name: 'Crispy fillet',
    summary: 'Breaded chicken, fries, dip',
    description:
        'A breaded chicken fillet with lemon, a cup of fries and a creamy dip.',
    ingredients: ['Chicken', 'Breadcrumbs', 'Lemon', 'Fries', 'Dip'],
    category: 'Chicken',
    priceCents: 1199,
    rating: 4.6,
    wait: '20–25 min',
    calories: 840,
  ),
  Dish(
    id: 'herb-roast',
    name: 'Herb roast chicken',
    summary: 'Whole roast, lemon, vegetables',
    description:
        'Slow-roasted chicken with lemon, carrots, onions and handfuls of herbs.',
    ingredients: ['Chicken', 'Lemon', 'Carrots', 'Onions', 'Herbs'],
    category: 'Chicken',
    priceCents: 1299,
    rating: 4.8,
    wait: '30–40 min',
    calories: 600,
    popular: true,
    optionTitle: 'Size',
    options: [DishOption('Half'), DishOption('Whole', extraCents: 900)],
  ),
  Dish(
    id: 'fiery-noodles',
    name: 'Fiery noodles',
    summary: 'Rice noodles, chilli, lime broth',
    description:
        'Wide rice noodles in a bright chilli and lime broth, finished with herbs and fresh chilli.',
    ingredients: ['Rice noodles', 'Chilli', 'Lime', 'Egg', 'Mint'],
    category: 'Noodles',
    priceCents: 1149,
    rating: 4.8,
    wait: '20–25 min',
    calories: 580,
    popular: true,
    optionTitle: 'Spice',
    options: [DishOption('Hot'), DishOption('Extra hot')],
  ),
  Dish(
    id: 'herb-broth',
    name: 'Herb broth noodles',
    summary: 'Thin noodles, beef, mint',
    description:
        'Thin rice noodles in a clear, gentle broth with beef, chilli and a big sprig of mint.',
    ingredients: ['Rice noodles', 'Beef', 'Mint', 'Chilli', 'Onion'],
    category: 'Noodles',
    priceCents: 1099,
    rating: 4.7,
    wait: '20–25 min',
    calories: 490,
  ),
  Dish(
    id: 'stir-fried',
    name: 'Stir-fried noodles',
    summary: 'Thin noodles, greens, carrot',
    description:
        'Thin noodles tossed fast in a very hot pan with spring greens and carrot.',
    ingredients: ['Noodles', 'Spring greens', 'Carrot', 'Soy sauce'],
    category: 'Noodles',
    priceCents: 949,
    rating: 4.5,
    wait: '15–20 min',
    calories: 530,
  ),
  Dish(
    id: 'bolognese',
    name: 'Bolognese',
    summary: 'Slow-cooked beef, tomato',
    description:
        'Spaghetti under a rich beef and tomato sauce that has been on the stove all morning.',
    ingredients: ['Spaghetti', 'Beef', 'Tomato', 'Parsley'],
    category: 'Pasta',
    priceCents: 1099,
    rating: 4.7,
    wait: '15–20 min',
    calories: 690,
  ),
  Dish(
    id: 'red-tagliatelle',
    name: 'Red tagliatelle',
    summary: 'Tomato, beans, parsley',
    description:
        'Wide ribbons of pasta in a tomato sauce with red beans and parsley.',
    ingredients: ['Tagliatelle', 'Tomato', 'Red beans', 'Parsley'],
    category: 'Pasta',
    priceCents: 999,
    rating: 4.5,
    wait: '15–20 min',
    calories: 610,
  ),
  Dish(
    id: 'basil-spaghetti',
    name: 'Basil spaghetti',
    summary: 'Pesto, peppers, basil',
    description:
        'Spaghetti turned through basil pesto with sweet peppers and fresh leaves.',
    ingredients: ['Spaghetti', 'Basil', 'Peppers', 'Olive oil'],
    category: 'Pasta',
    priceCents: 1049,
    rating: 4.6,
    wait: '15–20 min',
    calories: 570,
  ),
  Dish(
    id: 'margherita',
    name: 'Box margherita',
    summary: 'Tomato, mozzarella, basil',
    description:
        'Blistered crust, tomato and pools of mozzarella, sent out in the box straight from the oven.',
    ingredients: ['Dough', 'Tomato', 'Mozzarella', 'Basil'],
    category: 'Pizza',
    priceCents: 1299,
    rating: 4.9,
    wait: '20–30 min',
    calories: 900,
    popular: true,
    optionTitle: 'Size',
    options: [DishOption('Regular'), DishOption('Large', extraCents: 400)],
  ),
  Dish(
    id: 'rocket-parmesan',
    name: 'Rocket and parmesan',
    summary: 'Shaved parmesan, fresh rocket',
    description:
        'A pale, crisp base covered in rocket and wide shavings of parmesan after baking.',
    ingredients: ['Dough', 'Rocket', 'Parmesan', 'Olive oil'],
    category: 'Pizza',
    priceCents: 1349,
    rating: 4.7,
    wait: '20–30 min',
    calories: 840,
    optionTitle: 'Size',
    options: [DishOption('Regular'), DishOption('Large', extraCents: 400)],
  ),
  Dish(
    id: 'chilli-lime-salad',
    name: 'Chilli lime salad',
    summary: 'Avocado, leaves, chilli dressing',
    description:
        'Avocado and leaves under a warm chilli dressing, with tomatoes and lemon to squeeze.',
    ingredients: ['Avocado', 'Leaves', 'Tomato', 'Chilli', 'Lemon'],
    category: 'Salads',
    priceCents: 949,
    rating: 4.6,
    wait: '10–15 min',
    calories: 380,
    popular: true,
  ),
  Dish(
    id: 'tuna-pasta-salad',
    name: 'Tuna pasta salad',
    summary: 'Tuna, peppers, sweetcorn',
    description:
        'Cold pasta spirals with tuna, peppers, sweetcorn and cherry tomatoes.',
    ingredients: ['Pasta', 'Tuna', 'Peppers', 'Sweetcorn', 'Tomato'],
    category: 'Salads',
    priceCents: 899,
    rating: 4.4,
    wait: '10–15 min',
    calories: 450,
  ),
  Dish(
    id: 'citrus-plate',
    name: 'Citrus plate',
    summary: 'Grapefruit, orange, pomegranate',
    description: 'A plate of cold citrus with pomegranate, cut when you order.',
    ingredients: ['Grapefruit', 'Orange', 'Lemon', 'Pomegranate'],
    category: 'Dessert',
    priceCents: 599,
    rating: 4.5,
    wait: '5–10 min',
    calories: 160,
  ),
  Dish(
    id: 'pineapple',
    name: 'Fresh pineapple',
    summary: 'Ripe, chilled, peeled to order',
    description:
        'One ripe pineapple, peeled and sliced to order and sent out chilled.',
    ingredients: ['Pineapple'],
    category: 'Dessert',
    priceCents: 499,
    rating: 4.6,
    wait: '5–10 min',
    calories: 180,
  ),
];
