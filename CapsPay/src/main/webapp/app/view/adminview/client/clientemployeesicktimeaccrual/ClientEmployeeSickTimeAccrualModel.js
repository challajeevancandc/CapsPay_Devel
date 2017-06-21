/**
 * Admin's client - Client Employee Sick Time Accrual viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.client.clientemployeesicktimeaccrual.ClientEmployeeSickTimeAccrualModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.client.ClientEmployeeSickTimeAccrual'],
	alias : 'viewmodel.client-clientemployeesicktimeaccrual-viewmodel',
	stores : {
		/* ClientEmployeeSickTimeAccrual store declaration */
		clientEmployeeSickTimeAccrualList : {
			model : 'CapsPay.model.client.ClientEmployeeSickTimeAccrual',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'clientEmployeeSickTimeAccrualController/getClientEmployeeSickTimeAccrualList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		sickTimeAccrualRulesComboList : {
			model : 'CapsPay.model.rules.SickTimeAccrualRules',
			autoLoad : true,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'sickTimeAccrualRulesController/getSickTimeAccrualRulesComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});