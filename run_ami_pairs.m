%% script for calculating modulation indices based
clear all
cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/data');

%% Bouvier2011
data = readmatrix('Bouvier2011.csv');
data = data(3:end,:);

U = data(:,1:2);
A = data(:,3:4);

U = U(~any(isnan(U),2), :);
A = A(~any(isnan(A),2), :);

cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/code');
[T, group] = compute_ami_pairs(A,U);

%% Somers1999
% Read the CSV file
data = readmatrix('somers1999.csv');

% Skip the first two rows (headers + labels)
data = data(3:end,:);

U_minus = data(~any(isnan(data(:,1:2)),2), 1:2);
U_plus  = data(~any(isnan(data(:,3:4)),2), 3:4);
A_minus = data(~any(isnan(data(:,5:6)),2), 5:6);
A_plus  = data(~any(isnan(data(:,7:8)),2), 7:8);

cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/code');
[T, group] = compute_ami_pairs(A_minus, U_minus, A_plus, U_plus);

%% Bloem2019
data = readmatrix('Bloem2019');
data = data(3:end,:);

A = data(:,2);
U = data(:,4);

AMI = (A-U)./(A+U);

mean_AMI = mean(AMI);

%% Wannig2011
data = readmatrix('Wannig2011.csv');
data = data(3:end,:);

A_lin = data(~any(isnan(data(:,1:2)),2), 1:2);
U_lin = data(~any(isnan(data(:,3:4)),2), 3:4);
A_col = data(~any(isnan(data(:,5:6)),2), 5:6);
U_col = data(~any(isnan(data(:,7:8)),2), 7:8);
A_lincol = data(~any(isnan(data(:,9:10)),2), 9:10);
U_lincol = data(~any(isnan(data(:,11:12)),2), 11:12);
A_fate = data(~any(isnan(data(:,13:14)),2), 13:14);
U_fate = data(~any(isnan(data(:,15:16)),2), 15:16);

cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/code');
[T, group] = compute_ami_pairs(A_lin,U_lin,A_col,U_col,A_lincol,U_lincol,A_fate,U_fate);

%% Kerkoerle2017
data = readmatrix('Kerkoerle2017.csv');
data = data(3:end,:);

A = data(:,1:2);
U = data(:,3:4);

cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/code');
[T, group] = compute_ami_pairs(A,U);










