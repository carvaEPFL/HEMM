clear all; close all; clc

%% Parameters to set before starting - They must be in the Data subfolder
load('Data/Emme_network.mat'); % Load river network

%Filename containing flow discharge values and gauging station coordinates
FileQ = 'Q_EmmeRiver_ID2155'; % Insert the filename of the flow data

%Number of years for which the model runs
years        = 100;

%% Restoration
Restoration = 1; % 1 to apply width enlargement 
                 % 0 to avoid restoration
Slope_Adj = 1; % 1 to apply long-term slope adjustemnt 
               % 0 for short-term simulation

%Restoration size - ignored if Restoration==0
    Restored_ID = 2; %ID of the restored reach
    Restored_L = 600; %length of the restored reach
    Restored_W = 100; %width of the restored reach


%% Export results - See Export section below for name format
    Export = 0 ; % 1 to automatically save results
                 % 0 to avoid automatic save

%% Export figures - See Figure script for name format
    ExportFig = 0 ; % 1 to automatically save figures
                    % 0 to avoid automatic save

%% Flags along the model to activate sections
    % type of model for calculation
    % ModelType = 0    for Original model in Gonzalez
    % ModelType = 0.5; for Original model with minor changes depending on the flow regime
    % ModelType = 1;   for complete control on changes and implementations
    ModelType      = 1;

    if ModelType == 1 % activate changes to the original model
        Activation_barriers       = 1; % Apply or not the effect of all barriers
            Barriers_with_hydro       = 1; % Consider flow regime to discriminate LF and HF conditions for barrier overpass - No effects if Activation_barriers=0
                Spawning_with_hydro       = 1; % Consider flow regime for spawning distance depending on Type-2 barrier if LF during spawning season - No effects if Barriers_with_hydro=0 or HF during spawning month
        Bias_with_HSI             = 1; % Apply correction of b with HSI
        Dispersal_with_hydro      = 1; % Apply or not the effect of hydrology (extreme events) on the mean dispersal rate
        Dispersal_with_HSI        = 1; % To correct dispersal rate with the number of extreme events in a month (floods and droughts)
        CC_with_hydro             = 1; % Changes the CarryingCapacity (Habitat size) according to flow regime
        
        % string to define the fish dynamics
        % 'orig'  for the original equation - fish flux at each internal timestep
        % 'begin' for fish movement at the begininning of the month, before mortality
        % 'end'   for fish movement at the end of the month after mortality
        DynType                   = 'begin'; 

    elseif ModelType == 0.5
        Activation_barriers       = 1; % Apply or not the effect of all barriers
            Barriers_with_hydro       = 1; % Consider flow regime to discriminate LF and HF conditions for barrier overpass - No effects if Activation_barriers=0 - set 0 for Original model
                Spawning_with_hydro       = 1; % Consider flow regime for spawning distance depending on Type-2 barrier if LF during spawning season - No effects if Barriers_with_hydro=0 or HF during spawning month
    elseif ModelType == 0 
        Activation_barriers       = 1; % Apply or not the effect of all barriers
            Barriers_with_hydro       = 1; % Consider flow regime to discriminate LF and HF conditions for barrier overpass - No effects if Activation_barriers=0 - set 0 for Original model
    end

%% Flow regimes to simulate
    % if a list is provided, simulations will iterate
    % Kfr = 0   -->  Natural flow regime (Qavg from data)
    % Kfr = -1  -->  Qavg = min(Qavg) for the whole year (LF for the whole year)
    % Kfr > 0   -->  Qavg = Kfr * Qlim in periods of HF (LF and HF periods from data)
    Kfr                       = 0; %Include multiple values in an array, e.g., [0 0.5]

%% Flags for figures
    Flag_plot = 1; % 0 to avoid plotting figures
    if Flag_plot==1
        Plot_network_CC     = 1; %network with carrying capacity
        Plot_network_HSI    = 1; %network with mean annual HSI - Overwrite carrying capacity - Possible only with ModelType==1
        Plot_NodeID         = 1; %add node ID next to the point
        Plot_NodeID_vec     = 0; %add node ID to selected nodes only; set 0 for add node ID to all nodes (Plot_NodeID must be active)
             NodeID_vec     = [1 2 7 9]; %vectors of selected nodes

        %The following flags work only when Plot_network=1
            Plot_gauge      = 1; %plot location of the gauging station
            Plot_seed       = 1; %plot location of the initial fish 
            Plot_barriers   = 1; %plot locations of barriers
            Plot_FlowRegime = 0; %plot natural and altered flow regimes
    end

%% Model run accounting for flow regime    
    % Parameters and eventual restoration
        HEMM_S1_Parameters;
    % Arrays preallocation and Initial conditions
        HEMM_S2_Preallocation;
        HEMM_S3_InitialConditions;
    % iteration on flow regime    
        for i_Kfr = 1:length(Kfr)
            K_fr = Kfr(i_Kfr);
            % Hydro-Morphology
                HEMM_S4_HydroMorpho;
            % Flow regime    
                HEMM_S5_FlowRegime;
            % Dispersal Matrix
                HEMM_S6_DispersalMatrix;
            % Model computation
                HEMM_S7_MetaModel;
        end
        % Figures
            HEMM_S8_Figures;

%% Export
    if Export == 1
        if length(seed)<=2
            savefile = ['Results/Emme_Restore=',num2str(Restoration),'_Node0=',num2str(seed),'.mat'];
        else
            savefile = ['Results/Emme_Restore=',num2str(Restoration),'_Node0=many.mat'];
        end
        save(savefile,'n0_month','n1_month','n2_month',...
                  'n0_year','n1_year','n2_year',...
                  'n0_tot','n1_tot','n2_tot',...
                  'n0_Flux_month','n1_Flux_month','n2_Flux_month',...
                  'n0_Flux_year','n1_Flux_year','n2_Flux_year',...
                  'HSI_adu','HSI_alev','HSI_fry','HSI_juv');
    end