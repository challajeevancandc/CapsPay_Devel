/**
 * OT rule assignment detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.rules.overtime.assignment.RuleAssignment',{
	extend:'Ext.container.Container',
	xtype:'app-otruleassignment',
	title:'OT Rule Assignment',
	requires:[
	          'Ext.container.Container',
	          'CapsPay.view.rules.overtime.assignment.RuleAssignmentController',
	          'CapsPay.view.rules.overtime.assignment.RuleAssignmentModel',
	          'CapsPay.view.rules.overtime.assignment.AssignmentForm',
	          'CapsPay.view.common.CustomComboGrid'
	          ],
	controller:'otruleassignmentctrl',
	viewModel:{
		type:'otruleassignmentvm'
	},
	//added property to get the grid object and form dynamically
	gridReference:'overtimeAssignmentGrid',
	formReference:'overtimeAssignmentForm',
	//End
	layout:{
		type:'border',
		align:'stretch',
		pack:'start'
	}
	,
 items:[
        {	region:'center',
        	xtype:'customgrid',
        	reference :'overtimeAssignmentGrid',
        	autoScroll:true,
        	tbar : [ {
    			xtype : 'combo',
    			fieldLabel : 'Contract Name',
    			valueField : 'id',
    			displayField : 'contractName',
    			emptyText : 'Select Contract...',
    			reference : 'gridContractOvertimeRuleAssignmentCmb',
    			queryMode:'local',
    			width : '50%',
    			listConfig : {
    				minWidth : 300
    			},
    			bind : {
    				store : '{contractList}'
    			},
    			listeners : {
    				select : 'onContractSelect'
    			}

    		} ],
       	    columns: [ {xtype: 'rownumberer',width:40},
       	            {text:'Idhg Rule Assignment',width:150,hidden:true,dataIndex:'IdhgRuleAssignment'},
       	            {text:'IdhgRule',width:100,hidden:true,dataIndex:'IdhgRule'},
       	            {text:'IdContract',width:100,hidden:true,dataIndex:'IdContract'},
       	            {text:'IdUnionContract',width:100,hidden:true,dataIndex:'IdUnionContract'},
		            {text:'Id Schedule',width:100,hidden:true,align:'center',dataIndex:'IdSchedule'},
		            {text:'Id Schedule Occupation',width:100,hidden:true,dataIndex:'IdScheduleOccupation'},
		            {text:'Update Count',width:100,hidden:true,dataIndex:'UpdateCount'},
		            {text:'Union Id',width:100,hidden:true,dataIndex:'Description'},
		            {text:'Schedule',width:100,hidden:true,dataIndex:'Schedule'},
		            {text:'Occ Code',width:100,hidden:true,dataIndex:'OccCode'},
		            {text:'Budget',width:100,align:'center',dataIndex:'Budget'},
		            {text:'Special Rule',width:100,align:'center',dataIndex:'SpecialRule'},
		            {text:'Work State',width:100,dataIndex:'WorkState'},
		            {text:'Category',width:100,hidden:true,dataIndex:'Category'},
		            {text:'Work Zone',width:100,hidden:true,dataIndex:'WorkZone'},
		            {text:'Prod',width:100,align:'center',dataIndex:'Prod'},
		            {text:'Holiday Code',width:100,align:'center',dataIndex:'HolidayCode'},
		            {text:'Category',width:100,hidden:true,dataIndex:'Category'},
		            {text:'Number Of Days Worked',width:100,hidden:true,dataIndex:'NumberOfDaysWorked'},
		            {text:'Day Number',width:100,align:'center',dataIndex:'DayNumber'},
		            {text:'Day of Week',width:100,align:'center',dataIndex:'DayofWeek'},
		            {text:'WorkStatus',width:100,hidden:true,dataIndex:'Work Status'},
		            {text:'Day Time',width:100,align:'center',dataIndex:'DayTime'},
		            {text:'Rule Name',width:100,flex:1,align:'center',dataIndex:'RuleName'}
                     ],
        	bind:{
        		store:'{assignedRulesList}'
        	},
        	flex:1
        	},
        {
			xtype:'app-otassignmentform',
			region:'south',
			url:'',
			flex:1,
			split: true,
			collapsible:true,
			hideCollapseTool:true,
			header:false,
			reference:'overtimeAssignmentForm'
		}
       
       ]
});