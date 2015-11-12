/**
 * Eor Sui model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.EorSui', {
	extend : 'Ext.data.Model',
	idProperty : 'eorSuiId',
	fields : [
			{
				name : 'eorSuiId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'state',
				type : 'string'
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
				name : 'includeOtherStateSuiWagesInYtd',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'importDatetime',
				type : 'date'
			},
			{
				name : 'importFileName',
				type : 'string'
			},
			{
				name : 'deleted',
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
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});