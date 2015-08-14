/**
 * Eor-Agent model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.Agent', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'isActive'
			},
			{
				name : 'createDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.createDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'agentNumber'
			},
			{
				name : 'agentName'
			},
			{
				name : 'address1'
			},
			{
				name : 'city'
			},
			{
				name : 'country' // iso
			},
			{
				name : 'zip'
			},
			{
				name : 'email'
			},
			{
				name : 'phone1'
			},
			{
				name : 'phone2'
			},
			{
				name : 'fax'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateCount'
			}, {
				name : 'updateUser'
			} ]
});