%% clear
clc;
clear;
close all;

%% add filename
data_file = fileparts(mfilename('fullpath'));
addpath(data_file);
addpath(data_file,'function'); 
path_data = fullfile(data_file,'data\MS\test_DPA714_DATA'); 

img_cerebellum = spm_read_vols(spm_vol(fullfile(data_file,'atlas','rDesikan-Killiany_MNI_cerebellum.nii')));
img_brainstem = spm_read_vols(spm_vol(fullfile(data_file,'atlas','rDesikan-Killiany_MNI_brainStem.nii')));
infra_mask = (img_cerebellum > 0) | (img_brainstem > 0);

se = strel('sphere',2);
active_threshold = 1.0; 

%% preprocess
file11 = dir(path_data);
All_Result_subject = table();

for i = 1:length(file11)-2
   path01 = fullfile(file11(i+2).folder,file11(i+2).name); 
   disp(['Work in ',num2str(i),',  ',path01]);
   pet_file  = dir([path01,'\PMR*\sw*.nii']); 
   t2_mask_file = dir([path01,'\t1*\w_ples*.nii']);
   WM_file   = dir([path01,'\t1*\w_c2*.nii']);

   lesion_file = fullfile(t2_mask_file.folder,t2_mask_file.name);
   WM_name_file = fullfile(WM_file.folder,WM_file.name);
   pet_name_file = fullfile(pet_file.folder,pet_file.name);

   img_lesion =  spm_read_vols(spm_vol(lesion_file));
   img_WM =  spm_read_vols(spm_vol(WM_name_file));
   img_pet =  spm_read_vols(spm_vol(pet_name_file));

   img_pet(img_pet<0) = 0;
   img_pet(isnan(img_pet)) = 0;
   img_pet = double(img_pet); 
    
   WM_mask = img_WM > 0.9;
   
   %% process lesion
   img_lesion(isnan(img_lesion)) = 0;
   img_lesion(img_lesion > 0.3) = 1;
   t1_lesion = zeros(size(img_lesion));
   t1_lesion(img_lesion == 1) = 1;

   CC = bwconncomp(t1_lesion,26);
   final_lesion = zeros(size(t1_lesion));
   
    % lesion result
    valid_lesion_voxels = {};
    lesion_idx = 0;
     
   inital_lesion_number = CC.NumObjects;

   for k = 1:CC.NumObjects
       voxels = CC.PixelIdxList{k};
       single_lesion = zeros(size(t1_lesion));
       single_lesion(voxels) = 1;

       lesion_volume = length(voxels) * 8;
    
        % exclude lesion <=27 mm3
        if lesion_volume < 27
            continue;
        end

        % exclude infratentorial lesion
        if any(infra_mask(voxels))
            continue;
        end

        wm_ratio = mean(WM_mask(voxels));
        if wm_ratio > 0.75
            continue;
        end
        
        % 2-mm rim
        dilate_lesion = imdilate(single_lesion,se);
        global_rim = dilate_lesion - single_lesion;
        global_rim(global_rim < 0) = 0;
       
        %  WM core/rim
        wm_core = single_lesion .* WM_mask;
        wm_rim = global_rim .* WM_mask;

        % core/rim volume
        core_volume = sum(wm_core(:)) * 8;
        rim_volume = sum(wm_rim(:)) * 8;

        % exclude small core/rim
        if core_volume <= 27
            continue;
        end

        if rim_volume <= 27
            continue;
        end
        
        final_lesion(voxels) = 1;
        lesion_idx = lesion_idx + 1;
        valid_lesion_voxels{lesion_idx} = voxels;
   end

   % final lesion mask
   dilate_lesion = imdilate(final_lesion,se);
   global_rim = dilate_lesion - final_lesion;
   global_rim(global_rim < 0) = 0;

   % create NAWM
   NAWM = WM_mask & (~final_lesion) & (~global_rim);
   % PET normalization
   img_pet2 = img_pet ./ mean(img_pet(NAWM > 0));
   active_threshold = 1 + 1.96*std(img_pet2(NAWM > 0));

   % active voxels
   active_voxel = img_pet2 > active_threshold;

    % remove clusters <3 voxels
    CC_active = bwconncomp(active_voxel,26);
    clean_active = zeros(size(active_voxel));
    for n = 1:CC_active.NumObjects
        if length(CC_active.PixelIdxList{n}) >= 3
            clean_active(CC_active.PixelIdxList{n}) = 1;
        end
    end

 % lesion-wise classification
    lesion_result = struct();
    lesion_count = 0;

    for k = 1:length(valid_lesion_voxels)
        voxels = valid_lesion_voxels{k};

        % single lesion
        single_lesion = zeros(size(t1_lesion));
        single_lesion(voxels) = 1;

        % lesion volume
        lesion_volume = length(voxels) * 8;
        dilate_lesion = imdilate(single_lesion,se);
        rim = dilate_lesion - single_lesion;
        rim(rim < 0) = 0;

       % WM core/rim
        wm_core =  single_lesion .* WM_mask;
        wm_rim = rim .* WM_mask;

        % core/rim volume
        core_volume =  sum(wm_core(:)) * 8;
        rim_volume = sum(wm_rim(:)) * 8;

        % active core/rim
        core_active = clean_active & wm_core;
        rim_active = clean_active & wm_rim;

        % active ratio
        core_ratio = sum(core_active(:)) / sum(wm_core(:)) * 100;
        rim_ratio = sum(rim_active(:)) / sum(wm_rim(:)) * 100;

        % inactive lesion
        if core_ratio == 0 && rim_ratio == 0
            lesion_type = 'inactive';

        % rim-active lesion condition 1
        elseif core_ratio < 5 && (rim_ratio - core_ratio) >= 5
            lesion_type = 'rim-active';

        % rim-active lesion condition 2
        elseif core_ratio >= 5 && core_ratio <= 20 && rim_ratio >= 2 * core_ratio
            lesion_type = 'rim-active';

        % overall active lesion
        else
            lesion_type = 'overall-active';

        end

        % save result
        lesion_count = lesion_count + 1;
        lesion_result(lesion_count).lesion_id = lesion_count;
        lesion_result(lesion_count).lesion_volume = lesion_volume;
        lesion_result(lesion_count).core_volume = core_volume;
        lesion_result(lesion_count).rim_volume = rim_volume;
        lesion_result(lesion_count).core_active_ratio = core_ratio;
        lesion_result(lesion_count).rim_active_ratio = rim_ratio;
        lesion_result(lesion_count).type = lesion_type;
        lesion_result(lesion_count).core_active_PET_mean = mean(img_pet2(core_active));
        lesion_result(lesion_count).core_PET_mean = mean(img_pet2(wm_core>0));
        lesion_result(lesion_count).core_PET_max = max(img_pet2(wm_core>0));
        lesion_result(lesion_count).rim_active_PET_mean = mean(img_pet2(rim_active));
        lesion_result(lesion_count).rim_PET_mean = mean(img_pet2(wm_rim>0));
        lesion_result(lesion_count).rim_PET_max = max(img_pet2(wm_rim>0));

    end

    if lesion_count > 0

        all_types = {lesion_result.type};

        num_rim_active = sum(strcmp(all_types,'rim-active'));
        num_inactive =  sum(strcmp(all_types,'inactive'));
        num_overall_active = sum(strcmp(all_types,'overall-active'));

        fprintf('\n');
        fprintf('Subject %d summary:\n',i);
        fprintf('Total lesions: %d\n',lesion_count);
        fprintf('Rim-active lesions: %d\n', num_rim_active);
        fprintf('Inactive lesions: %d\n',num_inactive);
        fprintf('Overall-active lesions: %d\n',num_overall_active);

    else

        fprintf('\n');
        fprintf('Subject %d: no valid lesions.\n',i);

    end

    %% =========================
    all_types = {lesion_result.type};
    num_rim_active = sum(strcmp(all_types,'rim-active'));
    num_inactive = sum(strcmp(all_types, 'inactive'));
    num_overall_active = sum(strcmp(all_types, 'overall-active'));

% create subject row
    T_subject = table();
    T_subject.subject_id = {file11(i+2).name};
    T_subject.inital_lesions = inital_lesion_number;
    T_subject.last_total_lesions = lesion_count;
    T_subject.rim_active_n = num_rim_active;
    T_subject.inactive_n = num_inactive;
    T_subject.overall_active_n = num_overall_active;
    T_subject.rim_active_ratio = num_rim_active / lesion_count;
    T_subject.lesion_result =  {lesion_result};

    All_Result_subject =   [All_Result_subject; T_subject];

end

  