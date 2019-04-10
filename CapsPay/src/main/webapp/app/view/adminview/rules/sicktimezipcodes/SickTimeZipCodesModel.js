/**
 * Admin's rules - Sick Time Accrual Rules viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.rules.SickTimeZipCodes'],
	alias : 'viewmodel.rules-sicktimezipcodes-viewmodel',
	stores : {
		/* sicktimezipcodes store declaration */
		sicktimezipcodesList : {
			model : 'CapsPay.model.rules.SickTimeZipCodes',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'sickTimeZipCodesController/getSickTimeZipCodesList',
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