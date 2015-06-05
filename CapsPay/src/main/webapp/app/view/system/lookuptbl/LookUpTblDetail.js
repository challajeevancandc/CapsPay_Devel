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
	          'CapsPay.view.system.lookuptbl.LookUpTblForm',
	          'CapsPay.view.system.lookuptbl.LookUpTblGrid'
	          ],
	controller:'lookuptblctrl',
	viewModel:{
		type:'lookuptblviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'lookuptblgrid',
	formObjXtype:'lookuptblform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'lookuptblgrid',
        	region:'center',
        	bind:{
        		store:'{systemLookUpTbls}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onLookUpTblSelect'
        	}
        	},
        {
			xtype:'lookuptblform',
			url:'lookupController/addLookupValue',//CapsPay.util.Helper.getServicePath()+'Employees.json',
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