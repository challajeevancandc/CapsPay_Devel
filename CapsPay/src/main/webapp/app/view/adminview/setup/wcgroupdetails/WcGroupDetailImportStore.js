Ext.define('CapsPay.view.adminview.setup.wcgroupdetails.WcGroupDetailImportStore', {
	extend : 'Gearbox.data.file.Store',
	fields : [{
		name : 'wcGroupDetailId',
		type : 'int',
		mapping : {
			source : 'wcGroupDetailId'
		}
	}, {
		name : 'wcGroup',
		type : 'string',
		mapping : {
			source : 'WC Group'
		},
		mandatory : true
	}, {
		name : 'state',
		type : 'string',
		mapping : {
			source : 'WC State'
		},
		mandatory : true
	}, {
		name : 'wcCode',
		type : 'string',
		mapping : {
			source : 'WC Code'
		},
		mandatory : true
	}, {
		name : 'isBasedOnHours',
		type : 'int',
		mapping : {
			source : 'Is Based On Hours'
		},
		mandatory : true
	}, {
		name : 'isExcludeCorporations',
		type : 'int',
		mapping : {
			source : 'Is exclude Corp'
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
		name : 'limit',
		type : 'float',
		mapping : {
			source : 'Limit'
		},
		mandatory : true
	}, {
		name : 'effectiveDate',
		type : 'string',
		mapping : {
			source : 'Effective Date'
		},
		mandatory : true
	}/*, {
		name : 'subWorkersCompCode',
		type : 'string',
		mapping : {
			source : 'Sub W/C Code'
		},
		mandatory : true
	}*/],
	autoGuessMapping : false,
	proxy : {
		type : 'file',
		reader : {
			type : 'file.xlsx'
		},
		writer : 'file.xlsx'
	}
});