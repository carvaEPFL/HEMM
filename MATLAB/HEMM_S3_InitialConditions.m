%Initial conditions of the model

%% Initial nodes with fish
% seed = 68; % somewhere in the middle of the network    
% seed = [outlet]; %outlet node
seed = 1:n_nodes; %to seed all the nodes

%% Initial conditions for the simulation
IC_n0 = zeros(n_nodes,1);
IC_n1 = zeros(n_nodes,1);
IC_n2 = zeros(n_nodes,1);
IC_n1(seed) = CC_den .* Habitat_size(seed);    

