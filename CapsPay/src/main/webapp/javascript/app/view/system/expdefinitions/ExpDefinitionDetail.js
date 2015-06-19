/**
* system's ExpDefinition details
* @author svangara
*/

Ext.define('CapsPay.view.system.expdefinitions.ExpDefinitionDetail',{
	extend:'Ext.container.Container',
	xtype:'system-expdefinitiondetail',
	title:'Expense Definition',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionDetailModel',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionDetailController',
	          'CapsPay.view.system.expdefinitions.ExpDefinitionForm'//,
	          //'CapsPay.view.system.expdefinitions.ExpDefinitionGrid'
	          ],
	controller:'expdefinitionviewctrl',
	viewModel:{
		type:'expdefinitionviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'expdefinitionform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	titleText:'Expense Definition',
        	region:'center',
        	columns:[
        	         {xtype: 'rownumberer',width:40},
        	         {text:'Idexpense Definition',dataIndex:'IdexpenseDefinition',minWidth:200,flex:1,hidden:true},
        	         {text:'Update Count',dataIndex:'UpdateCount',minWidth:100,flex:1,hidden:true},
        	         {text:'Expense Code',dataIndex:'ExpenseCode',minWidth:150,flex:1},
        	         {text:'Expense Name',dataIndex:'ExpenseName',minWidth:250,flex:1},
        	         {text:'Expense Description',dataIndex:'ExpenseDescription',minWidth:250,flex:1},
        	         {text:'Am Pay Code',dataIndex:'AmPayCode',minWidth:120,flex:1},
        	         {text:'Scale Rate',dataIndex:'ScaleRate',minWidth:100,flex:1},
        	         {text:'Taxable',dataIndex:'Taxable',minWidth:100,flex:1},
        	         {text:'Fringeable',dataIndex:'Fringeable',minWidth:100,flex:1},
        	         {text:'PaySepCheck',dataIndex:'PaySepCheck',minWidth:100,flex:1,hidden:true}
        	         
        	         ],
        	bind:{
        		store:'{systemExpDefinition}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onExpDefinitionSelect'
        	}
        	},
        {
			xtype:'expdefinitionform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'expdefinitionform'
		}
       
       ]
});