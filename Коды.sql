#составить список уникальных брендов по данным всего анкетирования
with 	
top_ofm  as (select distinct top_ofm  as unique_brand from surv),
spont1   as (select distinct spont_1  as unique_brand from surv),
spont2   as (select distinct spont_2  as unique_brand from surv),
brand_1  as (select distinct brand_1  as unique_brand from surv),
brand_2  as (select distinct brand_2  as unique_brand from surv),
...
brand_N as (select distinct brand_N as unique_brand from surv),

all_brands as (
	select * from top_ofm 
	union all 
	select * from spont1
	union all 
	select * from spont2
	union all
	select * from brand_1
	union all 
	select * from brand_2
	union all 
	...
	select * from brand_N
)
select distinct unique_brand
from all_brands s;

#превращение массива в таблицу PostgreSQL c использованием массивов и функции unnest 
with brand_name as (
select  unnest(ARRAY[
top_ofm,spont_1, spont_2, brand_1, brand_2, brand_3, brand_4,
brand_5, brand_6, brand_7, brand_8, brand_9, brand_10,
brand_11, brand_12, brand_13, brand_14, brand_15,
brand_16, brand_17, brand_18, brand_19, brand_20,
brand_21, brand_22, brand_23, brand_24, brand_25,
brand_26, brand_27, brand_28, brand_29, brand_30,
brand_31, brand_32, brand_33, brand_34
]) as brand_name
from surv
)
select distinct brand_name
from brand_name


#Исключить дублирование брендов. Если бренд был назван в категории Top of mind или Спонтанно,
select 	
   top_ofm, spont_1, spont_2,
   case when brand_1 in (top_ofm, spont_1, spont_2) then null else brand_1 end, 
   case when brand_2 in (top_ofm, spont_1, spont_2) then null else brand_2 end,
   case when brand_3 in (top_ofm, spont_1, spont_2) then null else brand_3 end,
   ...
   case when brand_N in (top_ofm, spont_1, spont_2) then null else brand_N end	
from surv


#1.	Подсчет количества упоминаний брендов Top of mind
select top_ofm, count (top_ofm) as cnt_top_ofm
from surv_filter
where top_ofm is not null and top_ofm !=''
group by top_ofm
order by count (top_ofm) desc


#2.	Подсчет количества упоминаний брендов “Спонтанно”:
with t_spont as (
	select unnest(ARRAY[spont_1, spont_2]) as spont
	from surv_filter
)
select spont, count(spont) as cnt_spont
from t_spont 
where spont is not null and spont !=''
group by spont
order by count (spont) desc

#3.	Подсчет количества упоминаний брендов “C подсказкой”:
with t_brand as (
	select unnest(ARRAY[brand_1, brand_2, brand_3, brand_4, brand_5,
brand_6, brand_7, brand_8, brand_9, brand_10, brand_11,brand_12,
brand_13, brand_14, brand_15,brand_16, brand_17, brand_18,brand_19,
brand_20, brand_21, brand_22, brand_23, brand_24,brand_25,brand_26,
brand_27, brand_28, brand_29, brand_30, brand_31,brand_32,brand_33,
brand_34]) as brand_name
	from surv
)
select brand_name, count(brand_name) as cnt_brand_name
from t_brand 
where brand_name is not null and brand_name !=''
group by brand_name
order by count (brand_name) desc


#4.	Объединение полученных таблиц с ранее найденным списком уникальных брендов с фильтрацией и сортировкой
select 	ubn.brand_name as "Бренд",
		coalesce (cnt_top_ofm,0) as "Top of mind",
		coalesce (cnt_spont,0)  as "Спонтанное знание",
		coalesce (cnt_brand_name,0) as "C подсказкой"
from unique_brand_name  ubn 
left join Top_ofm_list  tol on ubn.brand_name  = tol.top_ofm
left join Spont_list sl on ubn.brand_name  = sl.spont
left join brand_name_list bnl on ubn.brand_name = bnl.brand_name
order by  coalesce (cnt_top_ofm,0) + coalesce (cnt_spont,0) desc,
  coalesce (cnt_brand_name,0) desc
limit 20





