/**
* system's Work Status details
* @author svangara
*/

Ext.define('CapsPay.view.system.workstatus.WorkStatusDetail',{
	extend:'Ext.container.Container',
	xtype:'system-workstatusdetail',
	title:'Work Status by Contract Type',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.workstatus.WorkStatusDetailModel',
	          'CapsPay.view.system.workstatus.WorkStatusDetailController',
	          'CapsPay.view.system.workstatus.WorkStatusForm'//,
	          //'CapsPay.view.system.workstatus.WorkStatusGrid'
	          ],
	controller:'workstatusviewctrl',
	viewModel:{
		type:'workstatusviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'workstatusform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	 dockedItems: [{
	        	    xtype: 'toolbar',
	        	    dock: 'top',
	        	    layout:'column',
	        	    
	        	    items: [{
	        	    	xtype : 'combo',
	        			bind : {
	        				store : '{contractTypeList}'
	        			},
	        			valueField : 'value',
	        			displayField : 'value',
	        			listConfig : {
	        				minWidth : 200
	        			},
	        			anchor : '30%',
	        			queryMode : 'local',
	        			fieldLabel : 'Contract Type',
	        			forceSelection : true,
	        			reference:'ComboContractTypeItemId',
	        			allowBlank : false,
	        			name : 'contractType',
	        			listeners : {
	        				select : 'onContractTypeSelect'
	        			}
	        	    }, {
	        	        xtype: 'combobox',
	        	        padding:'0 0 0 30px',
	        	        fieldLabel: 'Union',
	        	        name:'idunionlocal',
	        	        anchor:'25%'
	        	    }]
	        	}],
        	columns:[
        	         {xtype: 'rownumberer'},
        	         {text:'Idwork Status',dataIndex:'idworkStatus',minWidth:150,flex:1,hidden:true},
        	         {text:'Contract Type',dataIndex:'contractType',minWidth:100,flex:1,hidden:true},
        	         {text:'Idunionlocal',dataIndex:'idunionlocal',minWidth:100,flex:1,hidden:true},
        	         {text:'UpdateCount',dataIndex:'updateCount',minWidth:100,flex:1,hidden:true},
        	         {text:'Status',dataIndex:'workStatusDesc',minWidth:300,flex:1},
        	         {text:'Status Cd',dataIndex:'workStatus',minWidth:500,flex:1},
        	         {text:'Order',dataIndex:'workStatusOrder',minWidth:500,flex:1}
        	         ],
        	region:'center',
        	bind:{
        		store:'{systemWorkStatus}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onWorkStatusSelect'
        	}
        	},
        {
			xtype:'workstatusform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'workstatusform'
		}
       
       ]
});