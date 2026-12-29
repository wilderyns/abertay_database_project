# The Abertay Database Project

A simple database project for the aptly named Databases module. 

## The Brief 

This solution was designed to meet the brief outlined below. 

Crucially, in meeting this brief it was necessary that the SQL was front and centre - no ORM abstraction - as this was the source of all the marks for this programming side of the project. The barebones PHP? That doesn't count, viva the functions and procedures!

## The Project 

### Archiecture 
 
- Symfony 7
 - PHP 8.4
 - PostgreSQL 19
 - Docker 

### Running 

With the magic of Docker two lines are all you need (assuming you have Docker installed and running):

```bash
docker compose build
docker compose up
```

This builds the Dockerfile image (which creates a container from the PHP 8.4-trixie image) with a Postgres client so that the handy ScriptService can execute PHP files through the command line. Finally `docker compose up` creates the new container and a postgres19 container. 

Ensure the required environment variables are set.

### SQL Structure

Under the `sql/` directory you can find the scripts that make this project work. In the root are scripts 000-007 which drop everything, create everything, import seed data, create procedures and functions, import some generated demo data, and finally run a test suite. From there you'll find:

- `actions/` - really anything not covered by the CRUD operations, such as assignments, stock movements, and saving a customer. All these do is call the relevant procedure anyway, but I read them as more 'update' ajacent (in the case of assignments), 'kind of createy' (in the case of stock movements), and 'this should really be broken into seperate create and update' for customers. 
- `demo/` - demo scripts to generate everything from customers to department assignments. Employee creation and the departments themselves are handled by the seeds .csvs. 
- `functions/` - currently only 1 to get employee hours.
- `procedures/` - the actual operation for assignments, deletions, and other such stuff.
- `query/create/` - anything add_ is a straight database insertion relying on our table constraints to ensure data integrity. Anything create calls the relevant procedure. 
- `query/read/` - enough SELECT statements to sink a small boat.
- `query/update/` - straight UPDATE statements. Should the assignment procedure calls be here? Probably. 
- `query/delete/` - DELETEs are universally handled by procedures (to make it hard for critical business data to be deleted) so these are just procedure calls.
- `tests/` - tests.

### The PHP Side

### The Errant Python File

The python script `people_converter.py` was there to bulk out the provided people.csv into something that matches the ERD for the employees in this project - adding addresses, NI numbers, and the like. Comitted with the generated employees.csv already generated so just here for prosperity. 

