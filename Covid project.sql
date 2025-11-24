use covid_project;


select * from coviddeaths;

select * from coviddeaths
where continent is not null
order by 1,2;


-- Select Data that we are going to be starting with

select location,date,total_cases,new_cases,total_deaths,population 
from coviddeaths
where continent is not null
order by 1,2;

-- Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in your country

select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
from coviddeaths
where continent is not null and location like '%india%'
order by 1,2;

-- Total Cases vs Population
-- Shows what percentage of population infected with Covid
select location, date, population,total_cases,(total_cases/population)*100 as PercentageofpopulationInfected
from coviddeaths
where continent is not null 
order by 1,2;

-- Countries with Highest Infection Rate compared to Population

select location,population,max(date) Last_date,max(total_cases) as HighInfectionCount, max((total_cases/population))*100 as PercentageofInfectionCount
from coviddeaths
where continent is not null
group by location,population
order by PercentageofInfectionCount desc;

-- Countries with Highest Death Count per Population
select location,max(cast(replace(total_deaths,',','')as unsigned)) as Deathcases
from coviddeaths
where continent is not null
group by location
order by Deathcases desc;


-- BREAKING THINGS DOWN BY CONTINENT

-- Showing contintents with the highest death count per population

Select continent, MAX(cast(replace(Total_deaths,',','' )as unsigned)) as TotalDeathCount
From coviddeaths
Where continent is not null 
Group by continent
order by TotalDeathCount desc;

-- GLOBAL NUMBERS
Select SUM(new_cases) as total_cases, SUM(cast(replace(new_deaths,',','')as unsigned)) as total_deaths, SUM(cast(replace(new_deaths,',','') as unsigned))/SUM(New_Cases)*100 as DeathPercentage
From coviddeaths
Where location like '%states%'
and continent is not null 
Group By date
order by 1,2;

-- Total Population vs Vaccinations
-- Shows Percentage of Population that has recieved at least one Covid Vaccine

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
, (SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.Location Order by dea.location, dea.Date)/population)*100 as PercentageVaccinated
From coviddeaths dea
Join vaccination_data vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 
order by 2,3;

-- Using CTE to perform Calculation on Partition By in previous query

With PopvsVac
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
, (SUM(CAST(vac.new_vaccinations AS UNSIGNED)) OVER (Partition by dea.Location Order by dea.location, dea.Date)/population)*100
From coviddeaths dea
Join vaccination_data vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 
order by 2,3
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac



-- Creating View to store data for later visualizations

CREATE VIEW PercentPopulation_Vaccinated AS
SELECT 
    dea.continent,
    dea.location,
    dea.date,
    dea.population,
    vac.new_vaccinations,

    SUM(CAST(vac.new_vaccinations AS UNSIGNED))
        OVER (PARTITION BY dea.location ORDER BY dea.date) AS RollingPeopleVaccinated,

    (
        SUM(CAST(vac.new_vaccinations AS UNSIGNED))
            OVER (PARTITION BY dea.location ORDER BY dea.date) 
        / dea.population
    ) * 100 AS PercentageVaccinated

FROM coviddeaths dea
JOIN vaccination_data vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

select * from PercentPopulation_Vaccinated;
