Select * 
From portfolioProject1..CovidDeaths$
order by 3,4 

--Select * 
--From portfolioProject1..CovidVaccinations
--order by 3,4 

Select Location , date , total_cases , total_deaths ,population 
from portfolioProject1..CovidDeaths$
order by 1,2

-- looking   for total  cases vs total deaths 
-- shows likelihood of dying if we had covid in our country 
Select Location , date , total_cases , total_deaths ,(total_deaths/total_cases)*100 as Deathpercentage
From portfolioProject1..CovidDeaths$
where location like '%india%'
order by 1,2

-- looking at the totoal cases vs population -> just / population

-- hightest infect rate compared to population 
Select Location ,population ,MAX(total_cases) as highestInfectionCount , MAX((total_cases / population))* 100 as percentOFpopulationinfected
from portfolioProject1..CovidDeaths$
-- where location like '%states%'
group  by location,population
order by percentOFpopulationinfected desc

-- showing countires with highest death count per  
select  continent , MAX(cast(Total_deaths as int)) as TotalDeathCount
from portfolioProject1..CovidDeaths$
where continent is not null
--where location like '%states%'
group by continent
order by TotalDeathCount desc

--continets using highest death count per population 
-- global numbers
Select   date ,SUM(new_cases),-- total_cases , total_deaths ,(total_deaths/total_cases)*100 as Deathpercentage
From portfolioProject1..CovidDeaths$
--where location like '%india%'
where continent is not null
group by date
order by 1,2

--death %age globally acroos world 
Select   date ,SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/ SUM(new_cases)*100  as deathpercentage
From portfolioProject1..CovidDeaths$
--where location like '%india%'
where continent is not null
group by date
order by 1,2

-- looking at total vaccinations vs population 

Select dea.continent , dea.location , dea.date ,dea.population , vac.new_vaccinations
,SUM(CONVERT(int ,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location ,
dea.date) asRollingPeopleVaccinated
From portfolioProject1..CovidDeaths$ dea
Join portfolioProject1..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date =vac.date
where dea.continent is not null
order by 1,2,3

--use cte

With PopsVsVac (continent , location , date, population , new_vaccinations , rollingPeopleVaccinations)
as
(

Select dea.continent , dea.location , dea.date ,dea.population , vac.new_vaccinations
,SUM(CONVERT(int ,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location ,
dea.date) as RollingPeopleVaccinated
From portfolioProject1..CovidDeaths$ dea
Join portfolioProject1..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date =vac.date
where dea.continent is not null
--order by 1,2,3
)
Select *, (rollingPeopleVaccinations / population) *100
from PopsVsVac 


--temp table
DROP table if exists #percentPopulationVaccinated
create table #percentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rollingPeopleVaccinations numeric      
)
insert into #percentPopulationVaccinated
Select dea.continent , dea.location , dea.date ,dea.population , vac.new_vaccinations
,SUM(CONVERT(int ,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location ,
dea.date) as RollingPeopleVaccinated
From portfolioProject1..CovidDeaths$ dea
Join portfolioProject1..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date =vac.date
--where dea.continent is not null
--order by 1,2,3

Select *, (rollingPeopleVaccinations / population) *100
from #percentPopulationVaccinated 


--creating view tos tore data for alter visualisation s
create View percentPopulationVaccinated as
Select dea.continent , dea.location , dea.date ,dea.population , vac.new_vaccinations
,SUM(CONVERT(int ,vac.new_vaccinations)) OVER (Partition by dea.location order by dea.location ,
dea.date) as RollingPeopleVaccinated
From portfolioProject1..CovidDeaths$ dea
Join portfolioProject1..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date =vac.date
where dea.continent is not null
--order by 1,2,3

