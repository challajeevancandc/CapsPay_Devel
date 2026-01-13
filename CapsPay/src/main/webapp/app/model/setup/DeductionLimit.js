/**
 * Admin's setup - Deduction Limit model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.DeductionLimit', {
	extend : 'Ext.data.Model',
	idProperty : 'deductionLimitId',
	fields : [{
		name : 'deductionLimitId',
		type : 'int'
	}, {
		name : 'symmetryTaxId',
		type : 'int'
	}, {
		name : 'description',
		type : 'string'
	}, {
		name : 'year',
		type : 'int'
	}, {
		name : 'ytdLimit',
		type : 'float'
	}, {
		name : 'minimumAgeForCatchUp',
		type : 'int'
	}, {
		name : 'catchUpLimit',
		type : 'float'
	}, {
		name : 'superCatchUpLimit',
		type : 'float'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'createDatetime',
		type : 'date'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
        name : 'minimumAgeForSuperCatchUp',
        type : 'int'
    }, {
        name : 'maximumAgeForSuperCatchUp',
        type : 'int'
    }]
});