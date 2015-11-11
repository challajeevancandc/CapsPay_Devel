/**
 * This class is the view model for the OtherPayDefinition detail view of system
 * section in admin app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.otherpaydefinition.OtherPayDefinitionModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.system-otherpaydefinition-viewmodel',
					requires : [ 'CapsPay.model.system.OtherPayDefinition' ],
					stores : {
						systemOtherPayDefinitionList : {
							model : 'CapsPay.model.system.OtherPayDefinition',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'otherPayDefinitionController/getOtherPayDefinitionList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						// for contract name combo list
						contractComboList : {
							model : 'CapsPay.model.setup.Contracts',
							autoLoad : true,
							autoDestroy : true,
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