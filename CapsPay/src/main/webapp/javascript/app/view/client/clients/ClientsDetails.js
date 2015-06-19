Ext.define('CapsPay.view.client.clients.ClientsDetails',{
	extend:'Ext.container.Container',
	xtype:'clientsdetails',
	title:'Clients',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.client.clients.ClientsDetailsController',
	          'CapsPay.view.client.clients.ClientsDetailsModel',
	          'CapsPay.view.client.clients.ClientsForm',
	          'Ext.grid.Panel',
	          'CapsPay.view.common.CustomGrid'
	          ],
	controller:'clientsdetailctrl',
	viewModel:{
		type:'clientsviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'clientsform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'customgrid',
        	titleText : 'Clients',
        	//title:'Overtime Rule',
        	//fieldname:'Rule Name',
        	//searchTextDisplay:'Client Name',
       	    columns: [
       	           {xtype: 'rownumberer'},
//       	           {
//                       text     : 'idClient',
//                       flex     : 1,
//                       dataIndex: 'idClient',
//                       hidden:true
//                   },
//       	           {
//                       text     : 'UpdateCount',
//                       flex     : 1,
//                       dataIndex: 'UpdateCount',
//                       hidden:true
//                   },
       	           {
                         text     : 'Client Name',
                         flex     : 1,
                         dataIndex: 'clientName'
                     },
                     {
                         text     : 'Client Type',
                         flex     : 1,
                         dataIndex: 'ClientType'
                     },
//                     {
//                         text     : 'IdTrackingKeySet',
//                         flex     : 1,
//                         hidden:true,
//                         dataIndex: 'IdTrackingKeySet'
//                     },
//                     {
//                         text     : 'WComp',
//                         flex     : 1,
//                         hidden:true,
//                         dataIndex: 'WcompTypeCode'
//                     },
                     {
                         text     : 'AM Dept',
                         flex     : 1,
                         dataIndex: 'AmDept'
                     },
                     {
                         text     : 'User ID Prefix',
                         flex     : 1,
                         dataIndex: 'UserIdPrefix'
                     },
                     {
                         text     : 'SOW',
                         flex     : 1,
                         dataIndex: 'TimeCardSOW'
                     },
                     {
                         text     : 'Is Active',
                         width:100,
                         align:'center',
                         dataIndex: 'IsActive'
                     },
                     {
                         text     : 'Project Count',
                         flex     : 1,
                         dataIndex: 'ProjectCount'
                     },
                     {
                         text     : 'Send Check To Client',
                         flex     : 1,
                         dataIndex: 'IsSendCheckToClient'
                     }
                     ],
        	bind:{
        		store:'{clientsList}'
        	},
        	flex:1,
        	listeners:{
        		selectionchange:'onClientsSelect'
        	}
        	},
        {
			xtype:'clientsform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'clientsform'
		}
       
       ]
});