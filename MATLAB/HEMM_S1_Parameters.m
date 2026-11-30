%Model parameters

%% Time dimensions
    days        = 365; % Days per year
    len_mon     = [31 30 31 30 31 31 30 31 30 31 31 28];           % The year starts in March
    len_tot     = cumsum([0 31 30 31 30 31 31 30 31 30 31 31 28]); % Cumulative length throughout the year

%% Barriers
if Activation_barriers==1
    D = D_barriers;
else
    barriers = barriers * 0;
end

%% Dynamics model - set 'orig' for original model
if ~exist('DynType','var') %Original model - Flux at each timestep
    DynType = 'orig';
end

%% Barrier type limits for age class and flow conditions
% Low flow conditions - LF
    % BarLim_LF = [ Fry/Alevins ; Juveniles ; Adults]; 
    BarLim_LF   = [     0       ;     0     ;   1   ];
% High flow conditions - HF
    % BarLim_HF = [ Fry/Alevins ; Juveniles ; Adults]; 
    BarLim_HF   = [     0       ;     2     ;   2   ];

%% Restoration
if Restoration == 1 
    Width0 = Width(Restored_ID);
    %change width in the restored reach
    Width(Restored_ID) = Restored_W;

    %adjusting length of reaches
    Length(down_node(Restored_ID)) = Length(down_node(Restored_ID)) + Length(Restored_ID) - Restored_L;
    Length(Restored_ID) = Restored_L;
end

%% Population Parameters for all the models
% Mortality rate per age class
    mu0 = 0.003;
    mu1 = 0.002;    
    mu2 = 0.003;   

% Bias parameters per age class
    % Default downstream bias (difference between the probability of moving upstream and downstream)      
        b0 = 0;    %fry? alevins?
        b1 = -0.1; %juveniles    
        b2 = 0.1;  %adults
    if exist('Bias_with_HSI','var') && Bias_with_HSI %load values only when required
        % Extreme values for the logistic function
            bM1 = 2 * abs(b1); %max juvenils
            bm1 = abs(b1)/2;   %min juveniles
            bM2 = 2 * abs(b2); %max adults
            bm2 = abs(b2)/2;   %min adults
        % Coefficient and exponent for the logistic function
            % juveniles
                k1   = ((bM1 - abs(b1)) .* bm1) ./ ((bM1 - bm1) .* abs(b1));
                a1 = 2;
            % adults
                k2   = ((bM2 - abs(b2)) .* bm2) ./ ((bM2 - bm2) .* abs(b2));
                a2 = 2;
    end

% Dispersal rate parameters per age class
    % Default values
        l0_0 = 0;     %fry? alevins?
        l1_0 = 0.015; %juveniles %0.015
        l2_0 = 0.06;  %adults %0.06
    if exist('Dispersal_with_HSI','var') && Dispersal_with_HSI %load values only when required
        % Parameters for the logistic function
            kLmax = 2; %l_max-to-l_0 ratio
            kLmin = 1/10; %l_min-to-l_0 ratio
            HSImin = 0.2; %HSI for which l=l_max
            HSI0 = 0.6;  %HSI for which l=l_0
            HSImax = 1; % %HSI for which l=l_min
    end
    
% Spawning characteristics
    % End of spawning season - it lasts from month=1 to month=EndSpawn
        SpawnEnd = 4; % usually 4-month long
    % Number of spawned egges for each adult female
        F = 340;
    % Hatching probability at low density
        sigma0 = 0.1;   
    % Deterrence distance for spawning migration [m]
        DD = 2000; %range 500-9500
    % Score for spawing suitability related to drainage area (3 should be a parameter)
        Spawning_suitability = log(drainage_area*1e6) .^ -3; 
    % Spawning migration matrix using gravity model based on spawning scores and distance along the network D
    % SM(i,j) is the probability that an adult living in node i migrate to j to spawn (and then go back to i). 
    % SM is based on the dispersal distance D, which includes only type-3 barriers. 
    % Class 2 can pass type 1 and 2 barriers during high flow (spawning)
        SM = repmat(Spawning_suitability',n_nodes,1).* exp(-D/DD);
        SM = SM ./ repmat(sum(SM,2),1,n_nodes); % Normalization along the rows
    % Average fish carriyng capacity [ind/m^2]
        CC_den = 0.83;  
    % Habitat size proportional to area [m^2]
        Habitat_size = (Width .* Length);  
    % Carrying capacity proportional to habitat size 
        CC = Habitat_size * CC_den;
