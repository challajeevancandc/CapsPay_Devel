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
				}
			}

		});