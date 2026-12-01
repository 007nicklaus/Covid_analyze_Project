
-- NAME: CovidDeaths
SELECT * 
FROM coviddeaths
ORDER BY 3,4;

-- NAME: CovidVaccinations
SELECT * 
FROM covidvaccinations
ORDER BY 3,4

-- select data that we are going to use
SELECT location,date,total_cases,new_cases,total_deaths,population
FROM coviddeaths
 
-- looking at total_cases vs total_deaths
-- show the likelehood in your country
SELECT location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 AS death_percentage
FROM coviddeaths
WHERE location like '%thai%'
ORDER BY 1,2

-- looking at total_cases vs population
SELECT location,date,total_cases,population,(total_cases/population)*100 AS got_cases_percetange
FROM coviddeaths
WHERE location like '%thai%'
ORDER BY 1,2

-- looking at the country with highest infession rate comapre to the population
SELECT location,population,MAX(total_cases) AS HighestInfesstionCount,MAX((total_cases/population)*100) AS percentage_population_infected
FROM coviddeaths
GROUP BY location,population
ORDER BY percentage_population_infected DESC

-- showing country with highest death count per population
SELECT
    location,
    population,
    MAX(CAST(total_deaths AS SIGNED)) AS TotalDeathCount
FROM coviddeaths
WHERE continent is not NULL
GROUP BY location, population
ORDER BY TotalDeathCount DESC;

-- select the total number of new cases and new deaths by date
SELECT date,SUM(new_cases),SUM(new_deaths)
FROM coviddeaths
GROUP BY date
ORDER BY 1,2

SELECT date,SUM(new_cases) AS total_Cases,SUM(new_deaths) AS total_Death,SUM(new_deaths)/SUM(new_cases)*100 AS DeathPercentage
FROM coviddeaths
GROUP BY date
ORDER BY 1,2

SELECT * FROM covidvaccinations

-- connect 2 tables by location and date
SELECT * 
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date

-- looking at total population vs vaccinations
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date
ORDER BY 2,3

SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (
PARTITION by dea.location
ORDER BY dea.date
)  AS RollingPeopleVaccinted
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date
ORDER BY 2,3

-- Use CTE
WITH PopvsVac (Continent,Location,Date,Population,New_Vaccinations,RollingPeopleVaccinted)
AS(
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (
PARTITION by dea.location
ORDER BY dea.date
)  AS RollingPeopleVaccinted
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date
)
SELECT *, (RollingPeopleVaccinted/Population)*100 AS VacbyPop
FROM PopvsVac

--  Use temp table
DROP TABLE if EXISTS PerPopulationVaccinted ;
CREATE TEMPORARY TABLE PerPopulationVaccinted
(Continent nvarchar(255),
Location nvarchar(255),
Date DATETIME,
Population NUMERIC,
New_vacctions NUMERIC,
RollingPeopleVaccinted NUMERIC
);

INSERT INTO PerPopulationVaccinted
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (
PARTITION by dea.location
ORDER BY dea.date
)  AS RollingPeopleVaccinted
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date;

SELECT *, (RollingPeopleVaccinted/Population)*100 AS VacbyPop
FROM PerPopulationVaccinted

-- create view
CREATE view PercentagePopulationVacinatted AS
SELECT dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
SUM(vac.new_vaccinations) OVER (
PARTITION by dea.location
ORDER BY dea.date
)  AS RollingPeopleVaccinted
FROM coviddeaths dea
JOIN covidvaccinations vac
on dea.location = vac.location
AND dea.date = vac.date