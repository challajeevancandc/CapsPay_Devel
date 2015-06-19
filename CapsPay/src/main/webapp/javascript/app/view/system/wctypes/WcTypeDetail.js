/**
* system's W/c Type details
* @author svangara
*/

Ext.define('CapsPay.view.system.wctypes.WcTypeDetail',{
	extend:'Ext.container.Container',
	xtype:'system-wctypedetail',
	title:'Workers Comp',
	
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.system.wctypes.WcTypeDetailModel',
	          'CapsPay.view.system.wctypes.WcTypeDetailController',
	          'CapsPay.view.system.wctypes.WcTypeForm',
	          'CapsPay.view.system.wctypes.WcTypeGrid',
	          'CapsPay.view.common.ComboGrid'
	          ],
	controller:'wctypeviewctrl',
	viewModel:{
		type:'wctypeviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'grid',
	formObjXtype:'wctypeform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	//xtype:'wctypegrid',
        	xtype:'grid',
//        	autoScroll:true,
//        	comboText:'Contract Type',
////        	comboStoreName:'{contractList}',
//        	comboEmptyText:'Select Contract...',
        	tbar:[{
        		xtype : 'app-commoncombo',
    			bind : {
    				store : '{contractTypeList}'
    			},
    			valueField : 'value',
    			displayField : 'value',
    			listConfig : {
    				minWidth : 300
    			},
//    			width:
    			queryMode : 'local',
    			fieldLabel : 'Contract Type',
    			forceSelection : true,
    			allowBlank : false,
    			name : 'contractType',
        		listeners:{
        			select:'onContractSelect'
        		}
        		
        	}],
        	
        	
        	region:'center',
        	columns:[
        	         {xtype: 'rownumberer'},
        	         {text:'Idax Work Comp Def',dataIndex:'idaxWorkCompDef',width:10,hidden:true},
        	         {text:'Contract Type',dataIndex:'contractType',width:80,hidden:true},
        	         {text:'UpdateCount',dataIndex:'updateCount',width:260,hidden:true},
        	         {text:'Work Comp Type',dataIndex:'workCompType',width:260},
        	         {text:'Description',dataIndex:'description',width:500},

        	         ],
        	bind:{
        		store:'{systemWcType}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		selectionchange:'onWcTypeSelect'
        	}
        	},
        {
			xtype:'wctypeform',
			url:'',//CapsPay.util.Helper.getServicePath()+'Employees.json',
			region:'south',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'wctypeform'
		}
       
       ]
});