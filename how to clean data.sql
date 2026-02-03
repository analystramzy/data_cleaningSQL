use world_layoffs;
select * from layoffs;

-- 1. remove dupilcates
-- 2. standerlize the data
-- 3. null and blanket 
-- 4. removing the useless columns 

create table layoffs_staging like layoffs ;

insert layoffs_staging
select * from layoffs ; 

select * from layoffs_staging;

-- let's remove the duplicates

with cte_for_dup as  
(
select * , row_number() over(partition by company,funds_raised_millions,location,industry,total_laid_off,percentage_laid_off,stage,country,`date`) as row_num
from layoffs_staging
)
select * from cte_for_dup where row_num > 1;

select * from layoffs_staging where
location = 'jakarta' ; 


CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` double DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

select * from layoffs_staging2  ;

insert into layoffs_staging2
select *, row_number() over(partition by company,funds_raised_millions,location,industry,total_laid_off,percentage_laid_off,stage,country,`date`) as row_num from layoffs_staging ; 

select * from layoffs_staging2;


select * from layoffs_staging2
where row_num>1;

SET SQL_SAFE_UPDATES = 0; -- safe mode

DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- let's standerlize the data now 

select * from layoffs_staging2;

update layoffs_staging2
set company= trim(company) ;

select distinct(industry) from layoffs_staging2
order by 1;

select distinct(industry) from layoffs_staging2
where industry like 'Crypto%';

update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';


select distinct(country) from layoffs_staging2
order by 1 ; -- notice that us is written twice in 2 diff ways 

select distinct(country) from layoffs_staging2 where 
country like 'United States%' ; -- see, we gotta remove this dot in the end 

update layoffs_staging2 
set country = 'United States'
where country like 'United States%';

-- let us deal with the date 
select `date` , str_to_date(`date`, '%m/%d/%Y')
from layoffs_staging2; -- but still doesn't the data type yet 

update layoffs_staging2
set `date`= str_to_date(`date`, '%m/%d/%Y');

Alter table layoffs_staging2
modify column `date` Date;

select * from layoffs_staging2;
-- now let's deal with the null and empty values.

select * from layoffs_staging2 
where total_laid_off is null and percentage_laid_off is null ; -- i feel these are useless values 


select * from layoffs_staging2 
where industry is null or industry = '';

select * from layoffs_staging2
where company = 'Airbnb';

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
 AND t2.industry IS NOT NULL
 AND t2.industry <> ''
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
   OR t1.industry = '';


delete from layoffs_staging2
where total_laid_off is null and percentage_laid_off is null ; -- i feel these are useless values 

select * from layoffs_staging2
where total_laid_off is null and percentage_laid_off is null ;

alter table layoffs_staging2
drop column row_num;

select * from layoffs_staging2;

-- this is the end of cleaning this data
-- now let's explore the data

