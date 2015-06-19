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
	          'CapsPay.view.system.stateminwages.StateMinWageForm'//,
	          //'CapsPay.view.system.stateminwages.StateMinWageGrid'
	          ],
	controller:'stateminwagectrl',
	viewModel:{
		type:'stateminwageviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'stateminwageform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	region:'center',
        	titleText:'State Minimum Wage',
        	columns:[
        	         {xtype: 'rownumberer',width:40},
        	         {text:'Idstate Min Wage',dataIndex:'IdstateMinWage',minWidth:150,flex:1,hidden:true},
        	         {text:'State Code',dataIndex:'StateCode',minWidth:100,flex:1},
        	         {text:'Loc Code',dataIndex:'LocCode',minWidth:100,flex:1},
        	         {text:'Update Count',dataIndex:'UpdateCount',minWidth:100,flex:1,hidden:true},
        	         {text:'Idlocation',dataIndex:'Idlocation',minWidth:100,flex:1,hidden:true},
        	         {text:'Min Wage',dataIndex:'MinWage',minWidth:100,flex:1},
        	         {text:'Effective Date',dataIndex:'EffectiveDate',minWidth:120,flex:1}
        	         ],
        	bind:{
        		store:'{systemStateMinWages}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onStateMinWageSelect'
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