/**
 * Admin's setup - Futa Credit Reduction model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.FutaCreditReduction', {
	extend : 'Ext.data.Model',
	idProperty : 'futaCreditReductionId',
	fields : [
			{
				name : 'futaCreditReductionId',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			},
			{
				name : 'year',
				type : 'int'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'createDatetime',
				type : 'date'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});