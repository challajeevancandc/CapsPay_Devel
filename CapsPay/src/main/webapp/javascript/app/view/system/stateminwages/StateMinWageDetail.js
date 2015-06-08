/**
 * this is the detail view of state min wage
 * @author svangara
 */

Ext.define('CapsPay.view.system.stateminwages.StateMinWageDetail',{
	extend:'Ext.container.Container',
	xtype:'system-stateminwagedetail',
	title:'State Minimum Wages',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.stateminwages.StateMinWageDetailModel',
	          'CapsPay.view.system.stateminwages.StateMinWageDetailController',
	          'CapsPay.view.system.stateminwages.StateMinWageForm',
	          'CapsPay.view.system.stateminwages.StateMinWageGrid'
	          ],
	controller:'stateminwagectrl',
	viewModel:{
		type:'stateminwageviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'stateminwagegrid',
	formObjXtype:'stateminwageform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'stateminwagegrid',
        	region:'center',
        	bind:{
        		store:'{systemStateMinWages}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onStateMinWageSelect'
        	}
        	},
        {
			xtype:'stateminwageform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'stateminwageform'
		}
       
       ]
});