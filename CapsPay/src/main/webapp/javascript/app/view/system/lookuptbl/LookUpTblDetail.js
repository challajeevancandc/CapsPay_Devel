/**
 * this is the detail view of lookup table
 * @author kshahu
 */

Ext.define('CapsPay.view.system.lookuptbl.LookUpTblDetail',{
	extend:'Ext.container.Container',
	xtype:'system-lookuptbldetail',
	title:'Lookup Table',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.lookuptbl.LookUpTblDetailModel',
	          'CapsPay.view.system.lookuptbl.LookUpTblDetailController',
	          'CapsPay.view.system.lookuptbl.LookUpTblForm'//,
	         // 'CapsPay.view.system.lookuptbl.LookUpTblGrid'
	          ],
	controller:'lookuptblctrl',
	viewModel:{
		type:'lookuptblviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'lookuptblform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	region:'center',
        	columns:[
        	         {xtype: 'rownumberer',width:40},
        	         {text:'IdLookUp',dataIndex:'id',minWidth:100,hidden:true},
        	         {text:'Lookup Name',dataIndex:'lookupName',minWidth:200,flex:1},
        	         {text:'Value',dataIndex:'value',minWidth:100,flex:1},
        	         {text:'Value Number',dataIndex:'valueNumber',minWidth:100,flex:1},
        	         {text:'Description',dataIndex:'description',minWidth:200,flex:1},
        	         {text:'Update Count',dataIndex:'updateCount',hidden:true,minWidth:100,flex:1}
        	         
        	         ],
        	bind:{
        		store:'{systemLookUpTbls}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onLookUpTblSelect'
        	}
        	},
        {
			xtype:'lookuptblform',
			url:'lookupController/addLookupValue',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'lookuptblform'
		}
       
       ]
});