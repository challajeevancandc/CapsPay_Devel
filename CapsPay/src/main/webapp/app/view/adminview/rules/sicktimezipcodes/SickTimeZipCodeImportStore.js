Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodeImportStore', {
	extend : 'Gearbox.data.file.Store',
	//SickTimeZipCodeImportStore
	fields : [{
		name : 'sickTimeZipCodeId',
		type : 'int',
		mapping : {
			source : 'Sick Time Zip Code Id'
		}
	}, {
		name : 'sickTimeAccrualRuleId',
		type : 'int',
		mapping : {
			source : 'Sick Time Accrual Rule Id'
		}
	}, {
		name : 'zipCodeFrom',
		type : 'string',
		mapping : {
			source : 'Zip Code From'
		},
		mandatory : true
	}, {
		name : 'zipCodeTo',
		type : 'string',
		mapping : {
			source : 'Zip Code To'
		},
		mandatory : true
	},{
		name : 'sickRuleName',
		type : 'string',
		mapping : {
			source : 'Sick Rule Name'
		}
	}],
	autoGuessMapping : false,
	proxy : {
		type : 'file',
		reader : {
			type : 'file.xlsx'
		},
		writer : 'file.xlsx'
	}
});