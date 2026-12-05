/* Tableau Portfolio Project queries for MySQL 8.0 or later. */

-- 1. Total cases, deaths, and deaths as a percentage of cases.
SELECT
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS SIGNED)) AS total_deaths,
    100.0 * SUM(CAST(new_deaths AS SIGNED))
        / NULLIF(SUM(new_cases), 0) AS DeathPercentage
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NOT NULL
    -- AND location LIKE '%states%'
-- GROUP BY `date`
ORDER BY total_cases, total_deaths;

-- Optional cross-check using the World aggregate, which includes International.
/*
SELECT
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS SIGNED)) AS total_deaths,
    100.0 * SUM(CAST(new_deaths AS SIGNED))
        / NULLIF(SUM(new_cases), 0) AS DeathPercentage
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE location = 'World'
-- GROUP BY `date`
ORDER BY total_cases, total_deaths;
*/

-- 2. Total deaths by aggregate location.
-- Exclude World, European Union, and International to match the original scope.
SELECT
    location,
    SUM(CAST(new_deaths AS SIGNED)) AS TotalDeathCount
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NULL
    AND location NOT IN ('World', 'European Union', 'International')
    -- AND location LIKE '%states%'
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- 3. Highest recorded infection count and percentage by location.
SELECT
    location,
    population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(100.0 * total_cases / NULLIF(population, 0)) AS PercentPopulationInfected
FROM `data_analyst_portfolio_project`.`CovidDeaths`
-- WHERE location LIKE '%states%'
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

-- 4. Highest recorded infection count and percentage by location and date.
SELECT
    location,
    population,
    `date`,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(100.0 * total_cases / NULLIF(population, 0)) AS PercentPopulationInfected
FROM `data_analyst_portfolio_project`.`CovidDeaths`
-- WHERE location LIKE '%states%'
GROUP BY location, population, `date`
ORDER BY PercentPopulationInfected DESC;

-- Additional queries from the original project.

-- 1. Recorded cumulative vaccination doses by location and date.
SELECT
    dea.continent,
    dea.location,
    dea.`date`,
    dea.population,
    MAX(vac.total_vaccinations) AS RollingPeopleVaccinated
    -- , 100.0 * MAX(vac.total_vaccinations) / NULLIF(dea.population, 0) AS PercentPeopleVaccinated
FROM `data_analyst_portfolio_project`.`CovidDeaths` AS dea
INNER JOIN `data_analyst_portfolio_project`.`CovidVaccinations` AS vac
    ON dea.location = vac.location
    AND dea.`date` = vac.`date`
WHERE dea.continent IS NOT NULL
GROUP BY dea.continent, dea.location, dea.`date`, dea.population
ORDER BY dea.continent, dea.location, dea.`date`;

-- 2. Total cases, deaths, and deaths as a percentage of cases.
SELECT
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS SIGNED)) AS total_deaths,
    100.0 * SUM(CAST(new_deaths AS SIGNED))
        / NULLIF(SUM(new_cases), 0) AS DeathPercentage
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NOT NULL
    -- AND location LIKE '%states%'
-- GROUP BY `date`
ORDER BY total_cases, total_deaths;

-- Optional cross-check using the World aggregate, which includes International.
/*
SELECT
    SUM(new_cases) AS total_cases,
    SUM(CAST(new_deaths AS SIGNED)) AS total_deaths,
    100.0 * SUM(CAST(new_deaths AS SIGNED))
        / NULLIF(SUM(new_cases), 0) AS DeathPercentage
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE location = 'World'
-- GROUP BY `date`
ORDER BY total_cases, total_deaths;
*/

-- 3. Total deaths by aggregate location.
SELECT
    location,
    SUM(CAST(new_deaths AS SIGNED)) AS TotalDeathCount
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NULL
    AND location NOT IN ('World', 'European Union', 'International')
    -- AND location LIKE '%states%'
GROUP BY location
ORDER BY TotalDeathCount DESC;

-- 4. Highest recorded infection count and percentage by location.
SELECT
    location,
    population,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(100.0 * total_cases / NULLIF(population, 0)) AS PercentPopulationInfected
FROM `data_analyst_portfolio_project`.`CovidDeaths`
-- WHERE location LIKE '%states%'
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

-- 5. Cases and deaths by location and date, with population.
-- Optional version with the death percentage.
/*
SELECT
    location,
    `date`,
    total_cases,
    total_deaths,
    100.0 * total_deaths / NULLIF(total_cases, 0) AS DeathPercentage
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NOT NULL
    -- AND location LIKE '%states%'
ORDER BY location, `date`;
*/

SELECT
    location,
    `date`,
    population,
    total_cases,
    total_deaths
FROM `data_analyst_portfolio_project`.`CovidDeaths`
WHERE continent IS NOT NULL
    -- AND location LIKE '%states%'
ORDER BY location, `date`;

-- 6. Cumulative vaccination doses per 100 people by location and date.
WITH PopvsVac (
    Continent, Location, `Date`, Population, New_Vaccinations, RollingPeopleVaccinated
) AS (
    SELECT
        dea.continent,
        dea.location,
        dea.`date`,
        dea.population,
        vac.new_vaccinations,
        SUM(CAST(vac.new_vaccinations AS SIGNED)) OVER (
            PARTITION BY dea.location
            ORDER BY dea.`date`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS RollingPeopleVaccinated
    FROM `data_analyst_portfolio_project`.`CovidDeaths` AS dea
    INNER JOIN `data_analyst_portfolio_project`.`CovidVaccinations` AS vac
        ON dea.location = vac.location
        AND dea.`date` = vac.`date`
    WHERE dea.continent IS NOT NULL
)
SELECT
    *,
    100.0 * RollingPeopleVaccinated / NULLIF(Population, 0) AS PercentPeopleVaccinated
FROM PopvsVac;

-- 7. Highest recorded infection count and percentage by location and date.
SELECT
    location,
    population,
    `date`,
    MAX(total_cases) AS HighestInfectionCount,
    MAX(100.0 * total_cases / NULLIF(population, 0)) AS PercentPopulationInfected
FROM `data_analyst_portfolio_project`.`CovidDeaths`
-- WHERE location LIKE '%states%'
GROUP BY location, population, `date`
ORDER BY PercentPopulationInfected DESC;
