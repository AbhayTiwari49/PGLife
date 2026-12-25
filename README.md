# PGLife

A full-stack web application for finding and exploring Paying Guest (PG) accommodations across cities. Users can browse listings by city, view detailed property information, filter options, and manage their interested properties.

## Features

- **City-Based Search:** Browse PG properties filtered by city (`get_properties_by_city.php`, `property_list.php`).
- **Property Details:** View amenities, pricing, ratings, and full details for each listing (`property_detail.php`).
- **User Authentication:** Sign up, log in, and log out securely (`logout.php`).
- **Interested Properties:** Save and manage favorite/liked PG listings.
- **Responsive Design:** Built with Bootstrap for desktop and mobile viewing.
- **React Support:** Includes React components for interactive property listings (alongside a non-React version in `property_list_without_react.php`).

## Tech Stack

- **Frontend:** HTML, CSS, Bootstrap, JavaScript, React
- **Backend:** PHP
- **Database:** MySQL (via XAMPP)

## How to Run Locally

1. **Clone the repository** into your XAMPP `htdocs` folder:
   ```bash
   cd C:\xampp\htdocs
   git clone [https://github.com/AbhayTiwari49/PGLife.git](https://github.com/AbhayTiwari49/PGLife.git)
