Ext.define('CapsPay.view.adminview.setup.costgroupdetails.OverHeadTypeImportWindowImportStore', {
	extend : 'Gearbox.data.file.Store',
	//SickTimeZipCodeImportStore
	fields : [ {
		name : 'overheadType',
		type : 'string',
		mapping : {
			source : 'Overhead Type'
		},
		mandatory : true
	} ,{
		name : 'overheadDescription',
		type : 'string',
		mapping : {
			source : 'Overhead Type Description'
		},
		mandatory : true
	} , {
		name : 'tk1Value',
		type : 'string',
		mapping : {
			source : 'AICP#'
		},
		mandatory : true
	}, {
		name : 'costGroup',
		type : 'string',
		mapping : {
			source : 'Cost Group'
		},
		mandatory : true
	}, {
		name : 'categoryType',
		type : 'string',
		mapping : {
			source : 'Category'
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