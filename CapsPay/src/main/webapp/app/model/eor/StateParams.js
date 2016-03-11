/**
 * Eor-Agent model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.StateParams', {
	extend : 'Ext.data.Model',
//	idProperty : 'agentId',
	fields : [
			{
				name : 'internalParamName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'regex',
				type : 'string'
			},
			{
				name : 'regexType',
				type : 'int'
			},
			{
				name : 'listValues',
				type : 'string'
			},
			{
				name : 'defaultValue',
				type : 'string'
			},
			{
				name : 'helpText',
				type : 'string'
			},
			{
				name : 'eorEmployeeW4StateId',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'string'
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'paramValue',
				type : 'string'
			},
			{
				name : 'eorEmployeeId',
				type : 'int'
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},{
				name : 'updateUser',
				type : 'int'
			},{
				name : 'userId',
				type : 'string'
			} ]
});