function SPM12_norm(path,pathPET)

%-----------------------------------------------------------------------
% Job saved on 03-Mar-2020 11:06:28 by cfg_util (rev $Rev: 6942 $)
% spm SPM - SPM12 (7219)
% cfg_basicio BasicIO - Unknown
% dtijobs DTI tools - Unknown
% impexp_NiftiMrStruct NiftiMrStruct - Unknown
%-----------------------------------------------------------------------
path2 = [pathPET,',1'];

matlabbatch{1}.spm.spatial.normalise.write.subj.def = {path};
matlabbatch{1}.spm.spatial.normalise.write.subj.resample = {path2};
matlabbatch{1}.spm.spatial.normalise.write.woptions.bb = [-90 -126 -72 
                                                             90 90 108];
% matlabbatch{1}.spm.spatial.normalise.write.woptions.bb = [-78 -112  -50
%  78   76   85];                                                         
matlabbatch{1}.spm.spatial.normalise.write.woptions.vox = [2 2 2];
matlabbatch{1}.spm.spatial.normalise.write.woptions.interp = 4;
matlabbatch{1}.spm.spatial.normalise.write.woptions.prefix = 'w_';


spm_jobman('run',matlabbatch);                                                                   
clear matlabbatch;

end