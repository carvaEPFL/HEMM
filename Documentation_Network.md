# Network data documentation

## 

## Overview

This document describes the variables present in the network data file. Units of specific quantities are reported in square brackets. 

For the sake of clarity, variable size is reported for a network with N internal nodes and a "ghost" outlet (node 0).
K-size of "X\_full" and "Y\_full" depends on the spatial discretization of the real river-reach traces.



## Contents

|Variable|Size / type|Description|
|-|-:|-|
|n\_nodes|N / scalar integer|Number of network nodes/elements reported by the file \[-]|
|outlet|N / scalar integer|Index identifying the outlet node \[-]|
|AD|(N+1) × (N+1) / sparse matrix|Adjacency matrix \[-]|
|D|N × N / numeric matrix|Pairwise distance matrix \[m]|
|D\_barriers|N × N / numeric matrix|Pairwise distance matrix accounting for Type-3 barriers \[m]|
|D\_spawn|N × N / numeric matrix|Pairwise distance matrix accounting for barriers during spawning period \[m]|
|Length|N × 1 / numeric vector|Length of river reaches \[m]|
|Width|N × 1 / numeric vector|Width of river reaches \[m]|
|slope|N × 1 / numeric vector|Bed slope of river reaches \[-] (optional)|
|Manning|N × 1 / numeric vector|Manning number of river reaches \[s m^(-1/3)] (optional)|
|X|(N+1) × 1 / numeric vector|X-coordinate array of nodes, in a specific CRS \[m]|
|Y|(N+1) × 1 / numeric vector|Y-coordinate array of nodes, in a specific CRS \[m]|
|X\_full|K × 1 / numeric vector|X-coordinates of points along river reaches, in a specific CRS \[m]|
|Y\_full|K × 1 / numeric vector|Y-coordinates of points along river reaches, in a specific CRS \[m]|
|barriers|N × 1 / integer vector|Barrier types per nodes (0,1,2, or 3). "0" means absence of barriers \[-]|
|degreein|N × 1 / integer vector|Number of upstream nodes \[-]|
|degreeout|N × 1 / integer vector|Number of downstream node \[-]|
|down\_node|N × 1 / integer vector|Downstream node ID \[-]|
|drainage\_area|N × 1 / numeric vector|Upstream drainage area \[km^2]|
|up\_nodes|N × 2 / numeric matrix|Upstream node ID \[-]|

## 



