Ext.define('CapsPay.view.adminview.setup.costgroupdetails.CostGroupDetailsImportWindowImportStore', {
	extend : 'Gearbox.data.file.Store',
	//SickTimeZipCodeImportStore
	fields : [ {
		name : 'costGroupDetailId',
		type : 'int',
		mapping : {
			source : 'Cost Group Id'
		}
	}, {
		name : 'tk1Value',
		type : 'string',
		mapping : {
			source : '#AICP'
		},
		mandatory : true
	}, {
		name : 'description',
		type : 'string',
		mapping : {
			source : 'Description'
		},
		mandatory : true
	},{
		name : 'categoryType',
		type : 'string',
		mapping : {
			source : 'Category'
		}
	},{
		name : 'costGroup',
		type : 'string',
		mapping : {
			source : 'Cost Group'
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