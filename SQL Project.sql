SELECT *
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 3,4

--SELECT *
--FROM ProjectPortfolio..CovidVaccinations
--ORDER BY 3,4

--LOOKING AT TOTAL CASES VS POPULATION 
SELECT location, date, total_cases, population, (total_cases/population)*100 as death_rate
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
--WHERE location LIKE '%States%'
ORDER BY 1,2

--LOOKING AT COUNTRIES WITH HIGHEST INFECTION RATES COMPARED TO  POPULATION 

SELECT location, MAX(total_cases) AS HighestInfectionCount, population, MAX((total_cases/population))*100 as PERCENTAGEOFINFECTION
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
--WHERE location LIKE '%States%'
GROUP BY location, population 
ORDER BY PERCENTAGEOFINFECTION desc

--SHOWING THE COUNTRIES WITH HIGHEST DEATH COUNT COMPARED TO POPULATION
SELECT location, MAX(CAST (total_deaths AS INT)) AS TOTALDEATHCOUNT 
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
--WHERE location LIKE '%States%'
GROUP BY location 
ORDER BY TOTALDEATHCOUNT desc

--LET'S BREAK THINGS DOWN BY CONTINENT 
SELECT location, MAX(CAST (total_deaths AS INT)) AS TOTALDEATHCOUNT 
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NULL
--WHERE location LIKE '%States%'
GROUP BY location
ORDER BY TOTALDEATHCOUNT desc

--SHOWIN THE CONTINENTS WITH HIGHEST DEATH COUNT COMPARED TO POPULATION
SELECT continent, MAX(CAST (total_deaths AS INT)) AS TOTALDEATHCOUNT 
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS not NULL
--WHERE location LIKE '%States%'
GROUP BY continent
ORDER BY TOTALDEATHCOUNT desc

--GLOBAL NUMBER 
SELECT  SUM(new_cases) as total_cases,SUM(CAST(new_deaths as int)) as total_deaths, SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as Death_Percentage
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
--WHERE location LIKE '%States%'
--GROUP BY date
ORDER BY 1,2

SELECT dea.continent, dea.location, dea.population, dea.date, vac.new_vaccinations
FROM ProjectPortfolio..CovidDeaths dea
JOIN ProjectPortfolio..CovidVaccinations vac ON dea.location = vac.location and dea.date = vac.date
WHERE dea.continent IS NOT NULL
order by 1,2,3

--LOOKING AT TOTAL POPULATION VS VACACINATION 
WITH POLVSVAC (Continent, Location, Population, Date, New_vaccinations, Cumulative_Vaccinations)
AS
(
    SELECT 
        dea.continent, 
        dea.location, 
        dea.population, 
        dea.date, 
        vac.new_vaccinations, 
        SUM(CONVERT(INT, vac.new_vaccinations)) 
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS Cumulative_Vaccinations
    FROM ProjectPortfolio..CovidDeaths dea
    JOIN ProjectPortfolio..CovidVaccinations vac 
        ON dea.location = vac.location 
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)

SELECT *,
       (CAST(Cumulative_Vaccinations AS FLOAT) / Population) * 100 AS VaccinationPercentage
FROM POLVSVAC;


--CREATING A VIEW TO SHOW 

CREATE VIEW PERCENTPOPULATIONVACCINATED AS
SELECT 
        dea.continent, 
        dea.location, 
        dea.population, 
        dea.date, 
        vac.new_vaccinations, 
        SUM(CONVERT(INT, vac.new_vaccinations)) 
            OVER (PARTITION BY dea.location ORDER BY dea.date) AS Cumulative_Vaccinations
    FROM ProjectPortfolio..CovidDeaths dea
    JOIN ProjectPortfolio..CovidVaccinations vac 
        ON dea.location = vac.location 
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL

    SELECT *
    FROM PERCENTPOPULATIONVACCINATED