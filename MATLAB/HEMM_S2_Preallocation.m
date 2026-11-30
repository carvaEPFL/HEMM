% Preallocation of arrays for fast computation

%% Age classes
    age_classes = {'adu', 'juv', 'fry', 'alev'}; % List of age classes  

%% Bias
% Up and downstream bias (if no nodes upstream b_up = bias Bertuzzo)  
    % Fry? Alevin?
        b0_up_1 = ones(n_nodes, length(len_mon))  * b0;
        b0_up_2 = ones(n_nodes, length(len_mon))  * b0;
        b0_down = ones(n_nodes, length(len_mon)) * -2 * b0;
    % Juveniles
        b1_up_1 = ones(n_nodes, length(len_mon)) * b1;
        b1_up_2 = ones(n_nodes, length(len_mon)) * b1;
        b1_down = ones(n_nodes, length(len_mon)) * -2 * b1;
    % Adults
        b2_up_1 = ones(n_nodes, length(len_mon)) * b2;
        b2_up_2 = ones(n_nodes, length(len_mon)) * b2;
        b2_down = ones(n_nodes, length(len_mon)) * -2 * b2;

%% Dispersal matrix
% Struct object with fields for the DP of each month
    DP0 = struct;
    DP1 = struct;
    DP2 = struct;
    for i_m = 1:12
        DP0.(['M',num2str(i_m)])=sparse(n_nodes,n_nodes,0);
        DP1.(['M',num2str(i_m)])=sparse(n_nodes,n_nodes,0);
        DP2.(['M',num2str(i_m)])=sparse(n_nodes,n_nodes,0);
    end

%% Abundances per age class
if ~exist('Kfr','var'), Kfr=0; i_Kfr=1; end % to build the arrays when Kfr is not set
% Abundance month by month for each node
    n0_month = zeros(n_nodes, years * 12, length(Kfr));
    n1_month = zeros(n_nodes, years * 12, length(Kfr));
    n2_month = zeros(n_nodes, years * 12, length(Kfr));

% Yearly average abundance for each node
    n0_year = zeros(n_nodes, years, length(Kfr));
    n1_year = zeros(n_nodes, years, length(Kfr));
    n2_year = zeros(n_nodes, years, length(Kfr));

% Yearly average total abundance
    n0_tot = zeros(1,years, length(Kfr));
    n1_tot = zeros(1,years, length(Kfr));
    n2_tot = zeros(1,years, length(Kfr));

%% Fluxes per age class
% Incoming flux month by month for each node
    n0_Flux_month = zeros(n_nodes,years*12, length(Kfr));   % Incoming flux of class 0+ for each reach (row) and  month (column)
    n1_Flux_month = zeros(n_nodes,years*12, length(Kfr));   % Incoming flux of class 1+ for each reach (row) and  month (column)
    n2_Flux_month = zeros(n_nodes,years*12, length(Kfr));   % Incoming flux of class 2+ for each reach (row) and  month (column)

% Incoming flux year by year for each node
    n0_Flux_year = zeros(n_nodes,years, length(Kfr));   % Incoming flux of class 0+ for each reach (row) and  year (column)
    n1_Flux_year = zeros(n_nodes,years, length(Kfr));   % Incoming flux of class 1+ for each reach (row) and  year (column)
    n2_Flux_year = zeros(n_nodes,years, length(Kfr));   % Incoming flux of class 2+ for each reach (row) and  year (column)
