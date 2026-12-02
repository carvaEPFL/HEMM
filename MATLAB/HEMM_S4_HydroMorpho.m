%% HYDRO-MORPHOLOGICAL MODEL
% Compute Strahler order, flow discharge, manning coefficient and reach-averaged bed slope at each node 

%% Hydrological data
% Dayly flow discharge
    Q365_init=readmatrix(['Data/',FileQ],'Sheet',1);

%% Hydrology
    Qdayly_network = NaN(n_nodes,days);                 % Matrix with dayly discharges at each node (for 365 days)
    Qavg           = zeros(n_nodes, size(len_mon,2)-1); % Monthly average discharges
    SO   = NaN(n_nodes,1);                              % Strahler order
    
    %scaling relationship for flow discharge and catchment area Qi = (Ai / Atot)^a
    ID_UP = find(up_nodes(:,1)==0);
    syms a
    a = double(vpasolve( sum(drainage_area(ID_UP).^a) == max(drainage_area).^a, a));

% Compute Strahler order and assign the flow discharge to each node
while sum (isnan(Qdayly_network(:))) >= 1   % Continue while NaNs exist in Qdayly_network   
    for i = 1:n_nodes
        if down_node(i)==0 % Set the vector of the dayly discharges (Q365_initial) as the discharge at the mouth of the catchment
            Qdayly_network(i,:) = Q365_init(:); %#ok<*SAGROW>           
            % Compute Strahler Order for Node 1
            if up_nodes(i,2)>0
                if all(~isnan(SO(up_nodes(i,:)))) % Check if both upstream nodes have valid SO values, then assign the proper value
                    if SO(up_nodes(i,1)) == SO(up_nodes(i,2))
                        SO(i) = SO(up_nodes(i,1)) + 1;
                    else
                        SO(i) = max(SO(up_nodes(i,:)));
                    end
                end
            else
                if ~isnan(SO(up_nodes(i,1))) % Check if upstream node has valid SO values, then assign the same value
                    SO(i) = SO(up_nodes(i,1));
                end
            end
        end
        if up_nodes(i,1) == 0 && any(isnan (Qdayly_network(i,:))) % Distribute the discharges at the source nodes following the linear relation Qi = Qtot (Ai/Atot) (no upstream link)
            Qdayly_network(i,:) = Q365_init .* (drainage_area(i)./max(drainage_area)).^a; % Qi = (Ai / Atot)^a
            SO(i) = 1; % Strahler order 1 for source nodes
        elseif isnan(Qdayly_network(i,:))   % If any column is NaN
            if up_nodes(i,:)>0
                Qdayly_network(i,:) = Qdayly_network(up_nodes(i,1),:) + Qdayly_network(up_nodes(i,2),:); % Compile the discharge for the other nodes as continuity (output = Qdayly_network)
                if SO(up_nodes(i,1)) == SO (up_nodes(i,2)) % If upstream nodes have the same SO, then add 1
                    SO(i) = SO (up_nodes(i,1)) + 1;
                else
                    SO(i) = max(SO(up_nodes(i,:))); % If SO is different, keep the highest SO
                end
            else
                Qdayly_network(i,:) = Qdayly_network(up_nodes(i,1),:); % Compile the discharge for the other nodes as continuity (output = Qdayly_network)
                SO(i) = SO(up_nodes(i,1)); % If SO is different, keep the highest SO
            end
            
        end
    end
end

%% Compute the average discharge
for j = 1 : length(len_tot)-1
    Qavg(:,j) = mean(Qdayly_network(:,len_tot(j)+1:len_tot(j+1)),2); % Average discharge for each month
end
if exist('CC_with_hydro','var') && CC_with_hydro==1, Qmean_nat = Qavg; end 

%% Activation of barriers depending on flow conditions with respect to Qlim
    if Barriers_with_hydro == 1
        Qlim   = quantile(Qdayly_network, 0.66,2); % Qlim = Q124
        Month_HF = sparse(Qavg>=Qlim);
        Month_LF = sparse(Qavg< Qlim);
    else % seasonality from the original model
        Month_HF = sparse(repmat([1 1 1 1 0 0 0 0 1 1 1 1],n_nodes,1));
        Month_LF = sparse(repmat([0 0 0 0 1 1 1 1 0 0 0 0],n_nodes,1));
    end

%% Morphological data - Check availability of slope and roughness characteristics, otherwise assign values based on the Strahler order
% Manning coefficient [s m^-1/3]
try 
    if ~exist('Manning','var')
        load Data\Manning
    end
    while sum(isnan(Manning))>0
        Manning ((isnan(Manning)).*(SO == 1)==1) = 1/20;
        Manning ((isnan(Manning)).*(SO == 2)==1) = 1/27;
        Manning ((isnan(Manning)).*(SO == 3)==1) = 1/35;
        Manning ((isnan(Manning)).*(SO == 4)==1) = 1/42;
        Manning ((isnan(Manning)).*(SO == 5)==1) = 1/52;
        Manning ((isnan(Manning)).*(SO == 6)==1) = 1/65;
    end
catch
    Manning = zeros (size (up_nodes,1),1);
    Manning (SO == 1) = 1/20;
    Manning (SO == 2) = 1/27;
    Manning (SO == 3) = 1/35;
    Manning (SO == 4) = 1/42;
    Manning (SO == 5) = 1/52;
    Manning (SO == 6) = 1/65;
end

% Slope [-]
try 
    if ~exist('slope','var')
        load Data\slope
    end
    while sum(isnan(slope))>0
        slope ((isnan(slope)).*(SO == 1)==1) = 0.012;
        slope ((isnan(slope)).*(SO == 2)==1) = 0.0103;
        slope ((isnan(slope)).*(SO == 3)==1) = 0.0085;
        slope ((isnan(slope)).*(SO == 4)==1) = 0.0068;
        slope ((isnan(slope)).*(SO == 5)==1) = 0.0050;
        slope ((isnan(slope)).*(SO == 6)==1) = 0.00325;
    end
catch
    slope = zeros (size (up_nodes,1),1);
    slope (SO == 1) = 0.012;
    slope (SO == 2) = 0.0103;
    slope (SO == 3) = 0.0085;
    slope (SO == 4) = 0.0068;
    slope (SO == 5) = 0.0050;
    slope (SO == 6) = 0.00325;
end

% Slope Adjustment after Restoration (long-term morphodynamic equilibrium)
if Restoration == 1 && Slope_Adj == 1
    slope(Restored_ID) = slope(Restored_ID) * (Width0/Width(Restored_ID))^(14/33);    
end
