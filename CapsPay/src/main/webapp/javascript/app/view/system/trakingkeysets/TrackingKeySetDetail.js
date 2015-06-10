/**
* system's trakingkeyset details
* @author svangara
*/

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetDetail',{
	extend:'Ext.container.Container',
	xtype:'system-trakingkeysetdetail',
	title:'Expense Definition',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.trakingkeysets.TrackingKeySetDetailModel',
	          'CapsPay.view.system.trakingkeysets.TrackingKeySetDetailController',
	          'CapsPay.view.system.trakingkeysets.TrackingKeySetForm',
	          'CapsPay.view.system.trakingkeysets.TrackingKeySetGrid'
	          ],
	controller:'trakingkeysetviewctrl',
	viewModel:{
		type:'trakingkeysetviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'trakingkeysetgrid',
	formObjXtype:'trakingkeysetform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'trakingkeysetgrid',
        	region:'center',
        	bind:{
        		store:'{systemTrakingKeySet}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onTrakingKeySetSelect'
        	}
        	},
        {
			xtype:'trakingkeysetform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'trakingkeysetform'
		}
       
       ]
});