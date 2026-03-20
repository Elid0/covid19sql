select location, date, total_cases, new_cases, total_deaths, population
from public."CovidDeaths"
where continent is not null
order by 1,2

-- Total Cases vs Total Deaths

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as Death_Percentage
from public."CovidDeaths"
where location LIKE '%States' and continent is not null
order by location, DATE::date

-- Looking at Total Cases vs Population

select location, population, total_cases, (total_cases/population::double precision)*100 as population_percentage
from public."CovidDeaths"
--where location LIKE '%States'
order by location, DATE::date


-- Looking at Countries with highest infectionr rate compared to population
select location, population, MAX(total_cases) AS HighestInfectionCount, MAX((total_cases/population::double precision))*100 as infected_population_percentage
from public."CovidDeaths"
--where location LIKE '%States'
GROUP BY location, population
order by infected_population_percentage DESC


-- Showing Countries with Highest Death Count per Population
select location, MAX(total_deaths) as TotalDeathCount
from public."CovidDeaths"
where continent is not null
GROUP BY location
order by TotalDeathCount DESC


-- continent death count comparison
select location, MAX(total_deaths) as TotalDeathCount
from public."CovidDeaths"
where continent is null
GROUP BY location
order by TotalDeathCount DESC


-- Global Numbers per day
select SUM(new_cases) as total_cases, SUM(new_deaths) as total_deaths, 
SUM(new_deaths)/SUM(new_cases)*100 as Death_Percentage
from public."CovidDeaths"
where continent is not null
order by 1,2


-- Total Population vs Vaccinations
with popvsvacc as (
	select dea.continent, dea.location, dea.date, dea.population, vacc.new_vaccinations
	, SUM(vacc.new_vaccinations) OVER (Partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
	from public."CovidDeaths" as dea
	INNER JOIN public."CovidVaccinations" as vacc
		ON dea.location = vacc.location
		and dea.date = vacc.date
	where dea.continent is not null and vacc.new_vaccinations is not null
	order by 2,3
)

select *, (RollingPeopleVaccinated/population::double precision)*100 as proportion_vaccinated
from popvsvacc


CREATE VIEW PercentPopulationVaccinated as
	select dea.continent, dea.location, dea.date, dea.population, vacc.new_vaccinations
	, SUM(vacc.new_vaccinations) OVER (Partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
	from public."CovidDeaths" as dea
	INNER JOIN public."CovidVaccinations" as vacc
		ON dea.location = vacc.location
		and dea.date = vacc.date
	where dea.continent is not null and vacc.new_vaccinations is not null


