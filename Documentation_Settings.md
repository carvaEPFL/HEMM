# Settings documentation

## 

## Overview

This document describes the main settings available in the HEMM\_S0\_Main script.



## Contents

|Option / Variable|Size / type|Description|
|-|-:|-|
|years|1 / scalar integer|Number of years for running the simulation|
|Restoration|1 / scalar integer|set 1 to activate the restoration in a specific river reach|
|Slope\_Adj|1 / scalar integer|set 1 to activate long-term adjumst of bed slope in the restored river reach|
|Restored\_ID|1 / scalar integer|Node ID with restoration|
|Restored\_L|1 / numeric value|Length of restoration \[m]|
|Restored\_W|1 / numeric value|Width of restoration \[m]|
|Export|1 / scalar integer|Length of river reaches \[m]|
|ExportFig|1 / scalar integer|Width of river reaches \[m]|
|ModelType|1 / scalar integer|Effects of hydrological regime:<br />0 for model of Gonzalez et al. (2019) - simple hydrological regime<br />0.5 for minor implementation of hydrological regime effects<br />1 for full implementation of hydrological regime effects|
|Activation\_barriers|1 / scalar integer|1 to activate barrier effects on migration and spawning|
|Barriers\_with\_hydro|1 / scalar integer|1 to consider flow regime for barrier activation|
|Spawning\_with\_hydro|1 / scalar integer|1 to consider flow regime and barriers on spawning migration|
|Bias\_with\_HSI|1 / scalar integer|1 to correct bias with Habitat quality (HSI)|
|Dispersal\_with\_hydro|1 / scalar integer|1 to correct dispersal rate based statistical extreme events|
|Dispersal\_with\_HSI|1 / scalar integer|1 to correct dispersal rate based on HSI|
|CC\_with\_hydro|1 / scalar integer|1 to correct carrying capacity based on statistical extreme events|
|DynType|1 / scalar integer|Option for the differential equation solver:<br />'orig' for internal time steps and migration (Gonzalez et al., 2019)<br />'begin' for fish movement before applying the mortality rate<br />'end' for fish movement after applying the mortality rate|
|Kfr						|n × 1 / numeric array|Flow regime to simulate (choose one, at least):<br />0 for natural flow regime<br />-1 for low-flow regime throughout the year<br />k with k>0, to limit flow discharge (equal to k × Qlim) during high-flow periods|
|Flag\_plot|1 / scalar integer|1 to plot figures at the end of the simulation|



