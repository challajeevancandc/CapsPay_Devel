/**
 * setup Signatory Maintenance model
 * @author svangara
 */

Ext.define('CapsPay.model.setup.SignatoryMaintenance',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'officeAbrev'},
	        {name:'officeName'},
	        {name:'virtualOffice'},
	        {name:'city'},
	        {name:'state'},
	        {name:'zip'},
	        {name:'country'},
	        {name:'phone'},
	        {name:'fax'},
	        {name:'email'},
	        {name:'line1'},
	        {name:'line2'},
	        {name:'checkMemo'},
	        {name:'updateCount'},
	        {name:'updateUser'},
	        {name:'updateDateTime'},
	        {name:'deleted'},

	        ]
	
});