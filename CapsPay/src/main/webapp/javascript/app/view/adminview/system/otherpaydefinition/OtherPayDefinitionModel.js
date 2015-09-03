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
						systemOtherPayDefinition : {
							model : 'CapsPay.model.system.OtherPayDefinition',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',// CapsPay.util.Helper.getServicePath()+'Employees.json',
								reader : {
									type : 'json',
									rootProperty : 'd'
								}
							}
						}
					}

				});