/**
* system's PayTypeMapping details
* @author svangara
*/

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingDetail',{
	extend:'Ext.container.Container',
	xtype:'system-paytypemappingdetail',
	title:'PayType Mapping',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.paytypemapping.PayTypeMappingDetailModel',
	          'CapsPay.view.system.paytypemapping.PayTypeMappingDetailController',
	          'CapsPay.view.system.paytypemapping.PayTypeMappingForm',
	          'CapsPay.view.system.paytypemapping.PayTypeMappingGrid'
	          ],
	controller:'paytypemappingviewctrl',
	viewModel:{
		type:'paytypemappingviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'paytypemappinggrid',
	formObjXtype:'paytypemappingform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'paytypemappinggrid',
        	region:'center',
        	bind:{
        		store:'{systemPayTypeMapping}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onPayTypeMappingSelect'
        	}
        	},
        {
			xtype:'paytypemappingform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'paytypemappingform'
		}
       
       ]
});