/**
 * This is TrackingKeySet model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.TrackingKeySet', {
	extend : 'Ext.data.Model',
	idProperty : 'trackingKeySetId',
	fields : [
			{
				name : 'trackingKeySetId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'setName',
				type : 'string'
			},
			{
				name : 'tk1Name',
				type : 'string'
			},
			{
				name : 'tk1Allow',
				type : 'int'
			},
			{
				name : 'tk1Req',
				type : 'int'
			},
			{
				name : 'tk2Name',
				type : 'string'
			},
			{
				name : 'tk2Allow',
				type : 'int'
			},
			{
				name : 'tk2Req',
				type : 'int'
			},
			{
				name : 'tk3Name',
				type : 'string'
			},
			{
				name : 'tk3Allow',
				type : 'int'
			},
			{
				name : 'tk3Req',
				type : 'int'
			},
			{
				name : 'tk4Name',
				type : 'string'
			},
			{
				name : 'tk4Allow',
				type : 'int'
			},
			{
				name : 'tk4Req',
				type : 'int'
			},
			{
				name : 'tk5Name',
				type : 'string'
			},
			{
				name : 'tk5Allow',
				type : 'int'
			},
			{
				name : 'tk5Req',
				type : 'int'
			},
			{
				name : 'tk6Name',
				type : 'string'
			},
			{
				name : 'tk6Allow',
				type : 'int'
			},
			{
				name : 'tk6Req',
				type : 'int'
			},
			{
				name : 'tk7Name',
				type : 'string'
			},
			{
				name : 'tk7Allow',
				type : 'int'
			},
			{
				name : 'tk7Req',
				type : 'int'
			},
			{
				name : 'tk8Name',
				type : 'string'
			},
			{
				name : 'tk8Allow',
				type : 'int'
			},
			{
				name : 'tk8Req',
				type : 'int'
			},
			{
				name : 'tk9Name',
				type : 'string'
			},
			{
				name : 'tk9Allow',
				type : 'int'
			},
			{
				name : 'tk9Req',
				type : 'int'
			},
			{
				name : 'tk10Name',
				type : 'string'
			},
			{
				name : 'tk10Allow',
				type : 'int'
			},
			{
				name : 'tk10Req',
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
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]
});