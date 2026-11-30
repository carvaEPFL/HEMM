# Parameters documentation

## 

## Overview

This document describes the main parameters that can be changed in the HEMM\_S1\_Parameters script.



## Contents

|Option / Variable|Size / type|Description|
|-|-:|-|
|mu0<br />mu1<br />mu2|1 / numeric value|Mortality rate of age classes 0+, 1+ and 2+|
|b0<br />b1<br />b2|1 / numeric value|Default (calibrated) downstream bias for age classes 0+, 1+ and 2+|
|bM1<br />bm1|1 / numeric value|Maximum and minimum bias for age class 1+ (works if Bias\_with\_HSI is activated)|
|bM2<br />bm2|1 / numeric value|Maximum and minimum bias for age class 2+ (works if Bias\_with\_HSI is activated)|
|l0\_0<br />l1\_0<br />l2\_0|1 / numeric value|Default (calibrated) dispersal rate for age classes 0+, 1+ and 2+|
|kLmax<br />kLmin|1 / numeric value|Multiplying coefficients for maximum and minimum dispersal rate (works if Dispersal\_with\_hydro is activated)|
|HSImin<br />HSI0<br />HSImax|1 / numeric value|Corresponding HSI for maximum, mean (calibrated) and minimum dispersal rate (works if Dispersal\_with\_hydro is activated)|
|SpawnEnd|1 / scalar integer|Length of spawning season \[months]|
|F|1 / numeric value|Number of spawned eggs per adult female|
|sigma0|1 / numeric value|Hatching probability|
|DD|1 / numeric value|Spawning distance \[m]|
|CC\_den|1 / numeric value|Fish density at carrying capacity \[fish / m^2]|



