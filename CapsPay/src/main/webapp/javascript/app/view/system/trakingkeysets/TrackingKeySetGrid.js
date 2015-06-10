/**
 * This is trakingkeyset grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.trakingkeysets.TrackingKeySetGrid',{
	extend:'Ext.grid.Panel',
	xtype:'trakingkeysetgrid',
	title:'Tracking Key Sets',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idtracking Key Set',dataIndex:'IdtrackingKeySet',hidden:true},
	         {text:'UpdateCount',dataIndex:'UpdateCount',hidden:true},
	         {text:'Set Name',dataIndex:'SetName',width:315},
	         
	         {text:'Tk1 Name',dataIndex:'Tk1Name',width:105},
	         {text:'Tk1 Allow',dataIndex:'Tk1Allow',width:14,hidden:true},
	         {text:'Tk1 Req',dataIndex:'Tk1Req',width:14,hidden:true},
	         
	         {text:'Tk2 Name',dataIndex:'Tk2Name',width:105},
	         {text:'Tk2 Allow',dataIndex:'Tk2Allow',width:14,hidden:true},
	         {text:'Tk2 Req',dataIndex:'Tk2Req',width:14,hidden:true},
	         
	         {text:'Tk3 Name',dataIndex:'Tk3Name',width:105},
	         {text:'Tk3 Allow',dataIndex:'Tk3Allow',width:14,hidden:true},
	         {text:'Tk3 Req',dataIndex:'Tk3Req',width:14,hidden:true},
	         
	         {text:'Tk4 Name',dataIndex:'Tk4Name',width:105},
	         {text:'Tk4 Allow',dataIndex:'Tk4Allow',width:14,hidden:true},
	         {text:'Tk4 Req',dataIndex:'Tk4Req',width:14,hidden:true},
	         
	         {text:'Tk5 Name',dataIndex:'Tk5Name',width:105},
	         {text:'Tk5 Allow',dataIndex:'Tk5Allow',width:14,hidden:true},
	         {text:'Tk5 Req',dataIndex:'Tk5Req',width:14,hidden:true},
	         
	         {text:'Tk6 Name',dataIndex:'Tk6Name',width:105},
	         {text:'Tk6 Allow',dataIndex:'Tk6Allow',width:14,hidden:true},
	         {text:'Tk6 Req',dataIndex:'Tk6Req',width:14,hidden:true},
	         
	         {text:'Tk7 Name',dataIndex:'Tk7Name',width:105},
	         {text:'Tk7 Allow',dataIndex:'Tk7Allow',width:14,hidden:true},
	         {text:'Tk7 Req',dataIndex:'Tk7Req',width:14,hidden:true},
	         
	         {text:'Tk8 Name',dataIndex:'Tk8Name',width:105},
	         {text:'Tk8 Allow',dataIndex:'Tk8Allow',width:14,hidden:true},
	         {text:'Tk8 Req',dataIndex:'Tk8Req',width:14,hidden:true},
	         
	         {text:'Tk9 Name',dataIndex:'Tk9Name',width:105},
	         {text:'Tk9 Allow',dataIndex:'Tk9Allow',width:14,hidden:true},
	         {text:'Tk9 Req',dataIndex:'Tk9Req',width:14,hidden:true},
	         
	         {text:'Tk10 Name',dataIndex:'Tk10Name',width:105},
	         {text:'Tk10 Allow',dataIndex:'Tk10Allow',width:14,hidden:true},
	         {text:'Tk10 Req',dataIndex:'Tk10Req',width:14,hidden:true},
	         
	               
	         {text:'',dataIndex:'dummy',width:100},
	         
	         ]
});