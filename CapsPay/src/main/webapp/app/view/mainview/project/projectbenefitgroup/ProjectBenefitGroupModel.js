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
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'projectBenefitGroupController/getProjectBenefitGroupList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},

				benefitGroupComboList : {
					model : 'CapsPay.model.setup.BenefitGroup',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'benefitGroupController/getBenefitGroupComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				benefitProjectList: {
					model:'CapsPay.model.system.LookUpTable',
					autoLoad: true,
					proxy: {
				            type: 'ajax',
				            url:'lookupController/getContractTypeList',
				            extraParams:{
				            	lookupName:'BENEFIT_PROJ'		            	
				            },
				            reader: {
				                type: 'json',
				                rootProperty: ''
				            }
				        }
				}, 
				
				benefitSubProjectList: {
					model:'CapsPay.model.system.LookUpTable',
					autoLoad: true,
					proxy: {
				            type: 'ajax',
				            url:'lookupController/getContractTypeList',
				            extraParams:{
				            	lookupName:'BENEFIT_SUB_PROJ'		            	
				            },
				            reader: {
				                type: 'json',
				                rootProperty: ''
				            }
				        }
				}, 
			}

		});