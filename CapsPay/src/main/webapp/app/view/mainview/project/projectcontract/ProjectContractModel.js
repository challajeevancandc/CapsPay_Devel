/**
 * Project - ProjectContract detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectcontract.ProjectContractModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.project-projectcontract-viewmodel',
			requires : [ 'CapsPay.model.project.ProjectContract','CapsPay.model.setup.Contracts' ],
			stores : {
				projectContractList : {
					model : 'CapsPay.model.project.ProjectContract',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'projectContractController/getProjectContractList',
						reader : {
							type : 'json',
							rootProperty : ''
						},
						listeners : {
							datachanged : 'onStoreDataChange'
						}
					}
				},
				contractList : {
					model : 'CapsPay.model.setup.Contracts',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'contractController/getContractComboList',
						extraParams : {
							filterByParam : 'deleted',
							orderByParam1 : 'contractName',
							orderByParam2 : 'contractType'

						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				projectComboList : {
					model : 'CapsPay.model.client.Projects',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'projectController/getProjectHeaderComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});