/**
 * This is PayTypeMapping grid view
 * @author svangara
 */

Ext.define('CapsPay.view.system.paytypemapping.PayTypeMappingGrid',{
	extend:'Ext.grid.Panel',
	xtype:'paytypemappinggrid',
	title:'PayType Mapping',
	columns:[
	         {xtype: 'rownumberer',width:40},
	         {text:'Idgross Mapping',dataIndex:'idgrossMapping',width:10,hidden:true},
	         {text:'Idcontract',dataIndex:'idcontract',width:10,hidden:true},
	         {text:'Idunioncontract',dataIndex:'idunioncontract',width:10,hidden:true},
	         {text:'Idschedule',dataIndex:'idschedule',width:10,hidden:true},
	         {text:'Idscheduleoccupation',dataIndex:'idscheduleoccupation',width:10,hidden:true},
	         {text:'Meal Penalty',dataIndex:'mealPenalty',width:10,hidden:true},
	         {text:'UpdateCount',dataIndex:'updateCount',width:10,hidden:true},
	         {text:'Htg Pay Code',dataIndex:'htgPayCode',width:70},
	         {text:'Mult',dataIndex:'gMult',width:50},
	         {text:'Day Number',dataIndex:'dayNumber',width:120},
	         {text:'Work Status',dataIndex:'workStatusDesc',width:80},
	         {text:'Pay Type Code',dataIndex:'payTypeCode',width:80},
//	         {text:'Actual Work',dataIndex:'actualWork',width:120},
	         {text:'Pensionable',dataIndex:'pensionable',width:80,hidden:true},
	         {text:'Contract Name',dataIndex:'contractName',width:120},
	         {text:'Union Id',dataIndex:'unionId',width:90},
	         {text:'Schedule',dataIndex:'scheduleName',width:80},
	         {text:'Occ Code',dataIndex:'occCode',width:90},
	         {text:'Compable',dataIndex:'compable',width:25,hidden:true},
	         {text:'Taxable',dataIndex:'taxable',width:25,hidden:true},
	         {text:'Billable',dataIndex:'billable',width:25,hidden:true},
	         {text:'Holidayable',dataIndex:'holidayable',width:25,hidden:true},
	         {text:'Vacationable',dataIndex:'vacationable',width:25,hidden:true},
	         
	         {text:'Incl Gold Hrs In Weekly Gty',dataIndex:'inclGoldHrsInWeeklyGty',width:80},
	         {text:'Sort Order',dataIndex:'sortOrder',width:80}
	         
	         
	         
	         ]
});