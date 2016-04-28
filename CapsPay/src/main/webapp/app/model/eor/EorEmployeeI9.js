Ext.define('CapsPay.model.eor.EorEmployeeI9', {
	extend : 'Ext.data.Model',
	idProperty : 'eorEmployeeI9Id',
	fields : [
			{
				name : 'eorEmployeeI9Id',
				type  : 'int'
			},
			{
				name : 'eorEmployeeId',
				type  : 'int'
			},
			{
				name : 'documentA',
				type  : 'string'
			},
			{
				name : 'issuingAuthorityA',
				type  : 'string'
			},
			{
				name : 'documentNumberA', // Job title
				type  : 'string'
			},
			{
				name : 'expiryDateA',
				type  : 'string'
			},
			
			{
				name : 'documentB',
				type  : 'string'
			},
			{
				name : 'issuingAuthorityB',
				type  : 'string'
			},
			{
				name : 'documentNumberB', // Job title
				type  : 'string'
			},
			{
				name : 'expiryDateB',
				type  : 'string'
			},
			
			{
				name : 'documentC',
				type  : 'string'
			},
			{
				name : 'issuingAuthorityC',
				type  : 'string'
			},
			{
				name : 'documentNumberC', // Job title
				type  : 'string'
			},
			{
				name : 'expiryDateC',
				type  : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, 
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.createDatetime), Helper.getDefaultDateTimeFormat());
				}
			},{
				name : 'updateCount',
				type  : 'int'
			}, {
				name : 'updateUser',
				type  : 'int'
			},
			{
				name : 'userId',
				type  : 'string'
			}]
});