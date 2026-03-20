select saledateconverted, DATE(saledate)
from public."NashvilleHousing"

ALTER TABLE public."NashvilleHousing"
ADD saledateconverted date

UPDATE public."NashvilleHousing"
SET saledateconverted = DATE(saledate)

-- select *
-- from public."NashvilleHousing"
-- --where propertyaddress is null
-- order by parcelid

select a.parcelid, a.propertyaddress, b.parcelid, b.propertyaddress
, COALESCE(a.propertyaddress, b.propertyaddress)
from public."NashvilleHousing" as a
INNER JOIN public."NashvilleHousing" as b
	ON a.parcelid = b.parcelid
	AND a.uniqueid != b.uniqueid
where a.propertyaddress is null

UPDATE public."NashvilleHousing" as a
SET propertyaddress = COALESCE(a.propertyaddress, b.propertyaddress)
from public."NashvilleHousing" as b
WHERE a.parcelid = b.parcelid
	AND a.uniqueid != b.uniqueid
	AND a.propertyaddress is null

-->>>>>>>>> split data into new columns method 1

select propertyaddress
from public."NashvilleHousing"

select substring(propertyaddress, 1, POSITION(',' in propertyaddress)-1) AS address
, substring(propertyaddress, POSITION(',' in propertyaddress)+1, length(propertyaddress)) AS address
from public."NashvilleHousing"

ALTER TABLE public."NashvilleHousing"
ADD propertysplit_address character varying

UPDATE public."NashvilleHousing"
SET propertysplit_address = substring(propertyaddress, 1, POSITION(',' in propertyaddress)-1)

ALTER TABLE public."NashvilleHousing"
ADD propertysplit_city character varying

UPDATE public."NashvilleHousing"
SET propertysplit_city = substring(propertyaddress, POSITION(',' in propertyaddress)+1, length(propertyaddress))

-->>>>>>>>> split data into new columns method 2

select owneraddress
from public."NashvilleHousing"

select SPLIT_PART(owneraddress, ',', 1)
, SPLIT_PART(owneraddress, ',', 2)
, SPLIT_PART(owneraddress, ',', 3)
from public."NashvilleHousing"

ALTER TABLE public."NashvilleHousing"
ADD ownersplitaddress character varying

UPDATE public."NashvilleHousing"
SET ownersplitaddress = SPLIT_PART(owneraddress, ',', 1)

ALTER TABLE public."NashvilleHousing"
ADD ownersplit_city character varying

UPDATE public."NashvilleHousing"
SET ownersplit_city = SPLIT_PART(owneraddress, ',', 2)

ALTER TABLE public."NashvilleHousing"
ADD ownersplit_state character varying

UPDATE public."NashvilleHousing"
SET ownersplit_state = SPLIT_PART(owneraddress, ',', 3)

-- select * 
-- from public."NashvilleHousing"

-->>>>>>>>> case statement to standardize values

select distinct(soldasvacant), COUNT(soldasvacant)
from public."NashvilleHousing"
GROUP BY soldasvacant
order by count


select soldasvacant
, CASE when soldasvacant = 'Y' THEN 'Yes'
	   when soldasvacant = 'N' THEN 'No'
	   else soldasvacant
	   END
from public."NashvilleHousing"

UPDATE public."NashvilleHousing"
SET soldasvacant = CASE when soldasvacant = 'Y' THEN 'Yes'
	   when soldasvacant = 'N' THEN 'No'
	   else soldasvacant
	   END


-->>>>>>>>> duplicate values (dont delete data unless validation)

with rownumcte as (
	select *, ROW_NUMBER() OVER (
		PARTITION BY parcelid,
		propertyaddress,
		saleprice,
		saledate,
		legalreference
		ORDER BY uniqueid) as rownum 
	from public."NashvilleHousing"
	order by parcelid	
)

-- SELECT * from rownumcte
-- where rownum > 1

DELETE from public."NashvilleHousing"
where uniqueid IN (SELECT uniqueid from rownumcte
					where rownum > 1)


-->>>>>>>>> unused columns (dont delete data unless validation)

select * 
from public."NashvilleHousing"

ALTER TABLE public."NashvilleHousing"
DROP COLUMN owneraddress,
DROP COLUMN taxdistrict,
DROP COLUMN propertyaddress,
DROP COLUMN saledate
