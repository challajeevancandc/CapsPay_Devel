Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowStore',{
	extend: 'Ext.data.Store',
    idProperty : 'tcTaxOverrideId',
    fields : [
		{name : 'tcTaxOverrideId', type : 'int'},
		{name : 'timecardHeaderId', type : 'int'},
		{name : 'taxTypeId', type : 'int'},
		{name : 'description', type : 'string'},
		{name : 'taxOverrideAmount', type : 'auto'},
		{name : 'updateUser', type : 'int'},
		{name : 'gtnTaxAmount', type : 'float'},
		{name : 'taxWithHeld', type : 'float'},
		{name : 'netAmount', type : 'float'},
		{name : 'paySheetId', type : 'int'},
		{name : 'isErrored', type : 'int'}
	]
});