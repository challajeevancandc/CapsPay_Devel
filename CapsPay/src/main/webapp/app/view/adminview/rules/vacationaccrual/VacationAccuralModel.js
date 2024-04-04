Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.rules-vacationaccrual-viewmodel',
	stores : {
		creditTermsComboList : {
			// model : 'CapsPay.model.system.LookUpTable',
			// autoLoad : true,
			// proxy : {
			// 	type : 'ajax',
			// 	url : 'lookupController/getContractTypeList',
			// 	extraParams : {
			// 		lookupName : 'CLIENT_PAYMENT_TERMS'
			// 	},
			// 	reader : {
			// 		type : 'json',
			// 		rootProperty : ''
			// 	}
			// }
		}
	}
});