function SPM12_coreg(pathT1,pathPET)

%-----------------------------------------------------------------------
% Job saved on 02-Mar-2020 19:27:26 by cfg_util (rev $Rev: 6942 $)
% spm SPM - SPM12 (7219)
% cfg_basicio BasicIO - Unknown
% dtijobs DTI tools - Unknown
% impexp_NiftiMrStruct NiftiMrStruct - Unknown
%-----------------------------------------------------------------------
close all;
spm('defaults', 'PET');
spm_jobman('initcfg');
path1 = [pathT1,',1'];
path2 = [pathPET,',1'];


matlabbatch{1}.spm.spatial.coreg.estimate.ref = {path1};
matlabbatch{1}.spm.spatial.coreg.estimate.source = {path2};
matlabbatch{1}.spm.spatial.coreg.estimate.other = {''};
matlabbatch{1}.spm.spatial.coreg.estimate.eoptions.cost_fun = 'nmi';
matlabbatch{1}.spm.spatial.coreg.estimate.eoptions.sep = [4 2];
matlabbatch{1}.spm.spatial.coreg.estimate.eoptions.tol = [0.02 0.02 0.02 0.001 0.001 0.001 0.01 0.01 0.01 0.001 0.001 0.001];
matlabbatch{1}.spm.spatial.coreg.estimate.eoptions.fwhm = [7 7];



spm_jobman('run',matlabbatch);                                                                   
clear matlabbatch;

end