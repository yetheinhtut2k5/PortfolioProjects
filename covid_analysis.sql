-- All data in the CovidDeaths table
SELECT *
FROM CovidDeaths;

-- All data in the CovidVaccinations table
SELECT *
FROM CovidVaccinations;

-- Select Data that we are going to be using
SELECT location, date, total_cases, new_cases, total_deaths, population
FROM CovidDeaths
Order by 1,2;

-- Looking at Total Cases vs Total Deaths in United Kingdom
SELECT  location, 
        date, 
        total_cases, 
        total_deaths, 
        (CAST (total_deaths AS Float)/CAST (total_cases AS Float))*100 as DeathPercentage
FROM CovidDeaths
Where location like '%Kingdom%'
Order by 1,2;

-- Looking at Total Cases vs Total Deaths in World
SELECT  location, 
        date, 
        total_cases, 
        total_deaths, 
        (CAST (total_deaths AS Float)/CAST (total_cases AS Float))*100 as DeathPercentage
FROM CovidDeaths
Where continent IS NOT NULL
Order by 1,2;

-- Looking at Total Cases vs Population in United Kingdom
SELECT  location, date, 
        population,
        total_cases,
        (CAST (total_cases AS Float)/CAST (population AS Float))*100 as PercentagePopulationInfected
FROM CovidDeaths
Where location like '%Kingdom%'
Order by 1,2;

-- Looking at Total Cases vs Population in World
SELECT  location, date, 
        population,
        total_cases,
        (CAST (total_cases AS Float)/CAST (population AS Float))*100 as PercentagePopulationInfected
FROM CovidDeaths
Where continent IS NOT NULL
Order by 1,2;

-- Looking at Countries with Highest Infection Rate Compared to Population
SELECT  
    location, 
    population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(total_cases * 1.0 / population) * 100 AS PercentagePopulationInfected
FROM CovidDeaths
Where continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentagePopulationInfected DESC;

-- Showing Countries with Highest Death Count per Population
SELECT  
    location, 
    MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM CovidDeaths
Where continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- Showing Locations with Highest Death Count per Population
SELECT  
    location, 
    MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM CovidDeaths
Where continent IS NULL
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- Showing Continents with Highest Death Count per Population
SELECT  
    continent, 
    MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM CovidDeaths
Where continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- Global Death Percentage
SELECT 
    SUM(new_cases) AS TotalCases, 
    SUM(new_deaths) AS TotalDeaths, 
    SUM(CAST(new_deaths AS FLOAT)) / SUM(CAST(new_cases AS FLOAT)) * 100 AS DeathPercentage
FROM CovidDeaths
WHERE continent IS NOT NULL;

-- Looking at Total Population vs Vaccinations
Select cd.continent, cd.location, cd.date, cd.population, cv.new_vaccinations,
SUM(cv.new_vaccinations) OVER (PARTITION BY cd.location ORDER BY cd.location, cd.date) AS RollingPeopleVaccinated
FROM CovidDeaths cd
JOIN CovidVaccinations cv
ON cd.location = cv.location 
AND cd.date = cv.date
WHERE cd.continent IS NOT NULL
ORDER BY 2,3;

-- Use CTE
With PeopleVaccinated AS (
Select cd.continent, cd.location, cd.date, cd.population, cv.new_vaccinations,
SUM(cv.new_vaccinations) OVER (PARTITION BY cd.location ORDER BY cd.location, cd.date) AS RollingPeopleVaccinated
FROM CovidDeaths cd
JOIN CovidVaccinations cv
ON cd.location = cv.location 
AND cd.date = cv.date
WHERE cd.continent IS NOT NULL)

Select *, (CAST(RollingPeopleVaccinated AS FLOAT) / CAST(population AS FLOAT)) * 100 AS PercentagePopulationVaccinated
FROM PeopleVaccinated;

-- TEMP Table
DROP TABLE IF EXISTS PercentPopulationVaccinated;

CREATE TABLE PercentPopulationVaccinated (
    continent TEXT,
    location TEXT,
    date TEXT,
    population INTEGER,
    new_vaccinations INTEGER,
    RollingPeopleVaccinated REAL
);

INSERT INTO PercentPopulationVaccinated
SELECT 
    cd.continent, 
    cd.location, 
    cd.date, 
    cd.population, 
    cv.new_vaccinations,
    SUM(cv.new_vaccinations) OVER (
        PARTITION BY cd.location 
        ORDER BY cd.date
    ) AS RollingPeopleVaccinated
FROM CovidDeaths cd
JOIN CovidVaccinations cv
    ON cd.location = cv.location 
   AND cd.date = cv.date
WHERE cd.continent IS NOT NULL;

SELECT *,
       (RollingPeopleVaccinated * 100.0 / population) AS PercentagePopulationVaccinated
FROM PercentPopulationVaccinated;

-- Create View to store data for later visualization
DROP VIEW IF EXISTS PercentPopulationVaccinatedView;

CREATE VIEW PercentPopulationVaccinatedView AS
SELECT 
    cd.continent, 
    cd.location, 
    cd.date, 
    cd.population, 
    cv.new_vaccinations,
    SUM(cv.new_vaccinations) OVER (
        PARTITION BY cd.location 
        ORDER BY cd.location,
        cd.date
    ) AS RollingPeopleVaccinated
FROM CovidDeaths cd
JOIN CovidVaccinations cv
    ON cd.location = cv.location 
   AND cd.date = cv.date
WHERE cd.continent IS NOT NULL;

SELECT *
FROM PercentPopulationVaccinatedView;