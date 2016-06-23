/**
 * setup union model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.EorEmployeeDeductionUnion', {
	extend : 'Ext.data.Model',
//	idProperty : 'unionLocalId',
	fields : [
			{
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'parentUnion',
				type : 'string'
			},
			{
				name : 'nonUnion',
				type : 'int'
			},
			{
				name : 'allowOtPremium',
				type : 'int'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'phone1',
				type : 'string'
			},
			{
				name : 'phone2',
				type : 'string'
			},
			{
				name : 'fax',
				type : 'string'
			},
			{
				name : 'email',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
			},
			/*{
				name : 'checkMemo',
				type : 'string'
			},*/
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUserId',
				type : 'string'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				//format : 'Y-m-d',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});