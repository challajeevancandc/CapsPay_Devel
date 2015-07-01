/**
 * setup Signatory Maintenance model
 * @author svangara
 */

Ext.define('CapsPay.model.setup.SignatoryMaintenance',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'ideor'},
	        {name:'signatoryNumber'},
	        {name:'signatoryName'},
	        {name:'address1'},
	        {name:'address2'},
	        {name:'city'},
	        {name:'state'},
	        {name:'zip'},
	        {name:'country'},
	        {name:'phone1'},
	        {name:'phone2'},
	        {name:'fax'},
	        {name:'email'},
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        },
	        {name:'createDateTime'},

	        ]
	
});