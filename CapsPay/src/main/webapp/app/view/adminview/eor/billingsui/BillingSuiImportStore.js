Ext.define('CapsPay.view.adminview.eor.bilingsui.BillingSuiImportStore', {
	extend : 'Gearbox.data.file.Store',
	//BillingSuiImportStore
	fields : [{
		name : 'billingSuiId',
		type : 'int',
		mapping : {
			source : 'Billing Sui Id'
		}
	}, {
		name : 'state',
		type : 'string',
		mapping : {
			source : 'State'
		},
		mandatory : true
	}, {
		name : 'year',
		type : 'int',
		mapping : {
			source : 'Year'
		},
		mandatory : true
	}, {
		name : 'rate',
		type : 'float',
		mapping : {
			source : 'Rate'
		},
		mandatory : true
	}, {
		name : 'includeOtherStateSuiWagesInYtd',
		type : 'int',
		mapping : {
			source : 'Include Other State SUI Wages In YTD'
		},
		mandatory : true
	}, {
		name : 'effectiveDate',
		type : 'string',
		mapping : {
			source : 'Effective Date'
		},
		mandatory : true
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