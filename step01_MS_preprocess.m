%% clear
clc;
clear;
close all;

%% add filename
data_file = fileparts(mfilename('fullpath'));
addpath(data_file);
addpath(data_file,'function'); 
path_data = fullfile(data_file,'data\MS\test_DPA714_DATA'); 

%% preprocess
file11 = dir(path_data);
for i = 2%:length(file11)-2
   path01 = fullfile(file11(i+2).folder,file11(i+2).name); 
   disp(['Work in ',num2str(i),',  ',path01]);
   pet_file = dir([path01,'\PMR*\co*.nii']); 
   t1_file = dir([path01,'\t1*\co*.nii']);
   t2_file = dir([path01,'\t2*\co*.nii']);

   PET_name_path  = fullfile(pet_file.folder,pet_file.name);
   T1_name_path   = fullfile(t1_file.folder,t1_file.name);
   T2_name_path   = fullfile(t2_file.folder,t2_file.name);
   disp(PET_name_path);
   disp(T1_name_path);
   disp(T2_name_path);

   SPM12_LST(T1_name_path,T2_name_path);
   SPM12_coreg(T1_name_path,PET_name_path); 
   SPM12_seg(T1_name_path);
   
   file2 = dir(fullfile(path01,'t1*','y_*.nii'));  
   def_path = fullfile(file2.folder,file2.name); 
   disp(def_path);

   file3 = dir(fullfile(path01,'t1*','ples*.nii'));  
   t2_lesion_path = fullfile(file3.folder,file3.name); 
   disp(t2_lesion_path);

   c2_file2 = dir(fullfile(path01,'t1*','c2*.nii'));  
   c2_path = fullfile(c2_file2.folder,c2_file2.name); 
   % 
   SPM12_norm(def_path,PET_name_path);
   SPM12_norm(def_path,t2_lesion_path);
   SPM12_norm(def_path,c2_path);

   file2 = dir(fullfile(path01,'PMR*','w_*.nii'));  
   tau_path2 = fullfile(file2(1).folder,file2(1).name); 
   SPM12_smooth(tau_path2,8);  
  
end

