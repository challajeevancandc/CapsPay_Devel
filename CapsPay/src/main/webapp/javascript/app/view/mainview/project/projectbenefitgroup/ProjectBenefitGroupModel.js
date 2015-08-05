/**
 * This class is the view model for the project - ProjectBenefitGroup view in
 * Main app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.project-projectbenefitgroup-viewmodel',
			requires : [ 'CapsPay.model.project.ProjectBenefitGroup' ],
			stores : {
				projectBenefitGroupList : {
					model : 'CapsPay.model.project.ProjectBenefitGroup',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : '',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},

				// for BenefitGroup List
				benefitGroupComboList : {
					model : 'CapsPay.model.setup.BenefitGroup',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'benefitGroupController/getBenefitGroupComboList',
						reader : {
							type : 'json',
							rootProperty : 'd'
						}
					}
				},
			}

		});