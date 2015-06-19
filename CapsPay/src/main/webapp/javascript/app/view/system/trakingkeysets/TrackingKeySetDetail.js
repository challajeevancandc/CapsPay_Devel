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
	          'CapsPay.view.system.trakingkeysets.TrackingKeySetForm'//,
	         // 'CapsPay.view.system.trakingkeysets.TrackingKeySetGrid'
	          ],
	controller:'trakingkeysetviewctrl',
	viewModel:{
		type:'trakingkeysetviewmodel'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'customgrid',
	formObjXtype:'trakingkeysetform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	},
 items:[
        {	xtype:'customgrid',
        	region:'center',
        	titleText:'Tracking Key Sets',
        	columns:[
        	         {xtype: 'rownumberer',width:40},
        	         {text:'Idtracking Key Set',dataIndex:'IdtrackingKeySet',minWidth:150,hidden:true},
        	         {text:'Update Count',dataIndex:'UpdateCount',minWidth:150,hidden:true},
        	         {text:'Set Name',dataIndex:'SetName',minWidth:315,flex:1},
        	         {text:'Tk1 Name',dataIndex:'Tk1Name',minWidth:105,flex:1},
        	         {text:'Tk1 Allow',dataIndex:'Tk1Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk1 Req',dataIndex:'Tk1Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk2 Name',dataIndex:'Tk2Name',minWidth:105,flex:1},
        	         {text:'Tk2 Allow',dataIndex:'Tk2Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk2 Req',dataIndex:'Tk2Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk3 Name',dataIndex:'Tk3Name',minWidth:105,flex:1},
        	         {text:'Tk3 Allow',dataIndex:'Tk3Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk3 Req',dataIndex:'Tk3Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk4 Name',dataIndex:'Tk4Name',minWidth:105,flex:1},
        	         {text:'Tk4 Allow',dataIndex:'Tk4Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk4 Req',dataIndex:'Tk4Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk5 Name',dataIndex:'Tk5Name',minWidth:105,flex:1},
        	         {text:'Tk5 Allow',dataIndex:'Tk5Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk5 Req',dataIndex:'Tk5Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk6 Name',dataIndex:'Tk6Name',minWidth:105,flex:1},
        	         {text:'Tk6 Allow',dataIndex:'Tk6Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk6 Req',dataIndex:'Tk6Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk7 Name',dataIndex:'Tk7Name',minWidth:105,flex:1},
        	         {text:'Tk7 Allow',dataIndex:'Tk7Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk7 Req',dataIndex:'Tk7Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk8 Name',dataIndex:'Tk8Name',minWidth:105,flex:1},
        	         {text:'Tk8 Allow',dataIndex:'Tk8Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk8 Req',dataIndex:'Tk8Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk9 Name',dataIndex:'Tk9Name',minWidth:105,flex:1},
        	         {text:'Tk9 Allow',dataIndex:'Tk9Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk9 Req',dataIndex:'Tk9Req',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk10 Name',dataIndex:'Tk10Name',minWidth:105,flex:1},
        	         {text:'Tk10 Allow',dataIndex:'Tk10Allow',minWidth:105,flex:1,hidden:true},
        	         {text:'Tk10 Req',dataIndex:'Tk10Req',minWidth:105,flex:1,hidden:true},
        	         {text:'',dataIndex:'dummy',minWidth:100,flex:1}
        	         ],
        	bind:{
        		store:'{systemTrakingKeySet}'
        	},
        	flex:1,
        	split:true,
        	listeners:{
        		itemclick:'onTrakingKeySetSelect'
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