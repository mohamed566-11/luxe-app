import { Link } from 'react-router';

export default function MegaMenu() {
  const categories = [
    {
      title: 'Women',
      items: ['Dresses', 'Tops', 'Bottoms', 'Outerwear', 'Shoes', 'Accessories'],
    },
    {
      title: 'Men',
      items: ['Shirts', 'Pants', 'Jackets', 'Shoes', 'Accessories'],
    },
    {
      title: 'Collections',
      items: ['New Arrivals', 'Best Sellers', 'Sale', 'Trending'],
    },
  ];

  return (
    <div className="absolute top-full left-1/2 -translate-x-1/2 mt-2 bg-white shadow-lg rounded-lg border border-border p-8 w-[600px]">
      <div className="grid grid-cols-3 gap-8">
        {categories.map((category) => (
          <div key={category.title}>
            <h3 className="font-medium mb-4">{category.title}</h3>
            <ul className="space-y-2">
              {category.items.map((item) => (
                <li key={item}>
                  <Link
                    to={`/category/${item.toLowerCase().replace(' ', '-')}`}
                    className="text-sm text-muted-foreground hover:text-primary transition-colors"
                  >
                    {item}
                  </Link>
                </li>
              ))}
            </ul>
          </div>
        ))}
      </div>
    </div>
  );
}
