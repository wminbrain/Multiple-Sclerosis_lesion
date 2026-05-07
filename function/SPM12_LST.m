function SPM12_LST(pathT1,pathPET)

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


matlabbatch{1}.spm.tools.LST.lga.data_T1 = {path1};
matlabbatch{1}.spm.tools.LST.lga.data_F2 = {path2};
matlabbatch{1}.spm.tools.LST.lga.opts_lga.initial = 0.3;
matlabbatch{1}.spm.tools.LST.lga.opts_lga.mrf = 1;
matlabbatch{1}.spm.tools.LST.lga.opts_lga.maxiter = 50;
matlabbatch{1}.spm.tools.LST.lga.html_report = 1;



spm_jobman('run',matlabbatch);                                                                   
clear matlabbatch;

end