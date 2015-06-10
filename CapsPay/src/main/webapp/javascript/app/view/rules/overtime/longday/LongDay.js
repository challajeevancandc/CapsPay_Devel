/**
 * overtime long day detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.longday.LongDay',{
	extend:'Ext.container.Container',
	xtype:'otlongdaydetail',
	title:'Long Day Rules',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.rules.overtime.longday.LongDayController',
	          'CapsPay.view.rules.overtime.longday.LongDayModel',
	          'CapsPay.view.rules.overtime.longday.LongDayForm',
	          'Ext.grid.Panel'
	          ],
	controller:'otlongdayctrl',
	viewModel:{
		type:'otlongdayvm'
	},
	//added property to get the grid object and form xtype dynamically
	gridObjXtype:'grid',
	formObjXtype:'otlongdayform',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'grid',
        	autoScroll:true,
        	title:'Long Day Rules',
       	    columns: [ {xtype: 'rownumberer',width:40},
                     {   text     : 'Long Day Name',
                         flex     : 1,
                         dataIndex: 'LongDayName'
                     },
                     {
                         text     : 'Description',
                         flex     : 1,
                         dataIndex: 'Description'
                     },
                     {
                         text     : 'Idrule Long Day',
                         width:100,
                         hidden:true,
                         dataIndex: 'IdRuleLongDay'
                     },
                     {
                         text     : 'Update Count',
                         width:100,
                         hidden:true,
                         dataIndex: 'UpdateCount'
                     },
                     {
                         text     : 'Is Active',
                         width:100,
                         align:'center',
                         dataIndex: 'IsActive'
                     },
                     {
                         text     : 'Number Of Hours',
                         width:100,
                         align:'center',
                         dataIndex: 'NoOfHours'
                     },
                     {
                         text     : 'Penalty Start Hours',
                         width:100,
                         dataIndex: 'PenaltyStartHrs'
                     },
                     {
                         text     : 'Elapsed Hours',
                         width:100,
                         hidden:true,
                         dataIndex: 'ElapsedHrs'
                     },
                     {
                         text     : 'Include Travel',
                         width:100,
                         hidden:true,
                         dataIndex: 'IncludeTravel'
                     },
                     {
                         text     : 'Replace Hours After Penalty',
                         width:100,
                         align:'center',
                         dataIndex: 'ReplaceHoursAfterPenalty'
                     },
                     {
                         text     : 'DetailIndex',
                         width:100,
                         align:'center',
                         dataIndex: 'DetailIndex'
                     }
                     ],
        	bind:{
        		store:'{longDayRulesList}'
        	},
        	flex:1
        	,
        	listeners:{
        		selectionchange:'onOTLongDayRuleSelect'
        	}
        	},
        {
			xtype:'otlongdayform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'otlongdayform'
		}
       
       ]
});