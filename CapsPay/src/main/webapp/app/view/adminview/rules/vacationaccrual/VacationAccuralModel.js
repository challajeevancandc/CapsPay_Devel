Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel', {
	extend : 'Ext.app.ViewModel',
	requires:['CapsPay.model.rules.VacationAccrualEmpDetails','CapsPay.model.rules.VacationAccrualHistory'],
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
		},
		vacationAccrualFormStore : {
			model : 'CapsPay.model.rules.VacationAccrualEmpDetails',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				actionMethods: { create: 'POST', read: 'POST', update: 'POST', destroy: 'POST' },
				url : 'vacationAccrualController/getVacationEmployeeDetails',
				reader : {
					type : 'json',
					rootProperty : 'data'
				},
				extraParams : {
					eorEmployeeId : '',
					clientId : ''
				}
			}
		},
		vacationAccrualHistoryStore : {
			model: 'CapsPay.model.rules.VacationAccrualHistory',
			autoLoad: false,
			proxy: {
				type: 'ajax',

				url: 'vacationAccrualController/getVacationEmployeeDetails',
				reader: {
					type: 'json',
					rootProperty: 'data'
				},
				extraParams: {
					eorEmployeeId: '',
					clientId: ''
				}
			}

		}
	}
});