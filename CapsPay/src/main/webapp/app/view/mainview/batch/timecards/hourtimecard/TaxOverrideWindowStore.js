Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.TaxOverrideWindowStore',{
	extend: 'Ext.data.Store',
    idProperty : 'tcTaxOverrideId',
    fields : [
		{name : 'tcTaxOverrideId', type : 'int'},
		{name : 'timecardHeaderId', type : 'int'},
		{name : 'taxTypeId', type : 'int'},
		{name : 'description', type : 'string'},
		{name : 'taxOverrideAmount', type : 'float'},
		{name : 'updateUser', type : 'int'},
		{name : 'taxCalculatedOn', type : 'float'},
		{name : 'taxWithHeld', type : 'float'},
		{name : 'netAmount', type : 'float'}		
	]
});