/**
 * setup-Union Holiday  form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unionholidays.UnionHolidayForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'setupunionholidayform',
	bodyPadding:'20 10 20 10',
	autoScroll:true,
	layout:{
		type:'anchor',
		align:'stretch',
		pack:'start'
	},
	
	items:[
	       /*hidden field is used to save the form*/
			{
				xtype:'customtextfield',
				fieldLabel:'IdUnionHoliday',
				hidden:true,
				labelWidth:180,
				name:'id',
				anchor:'70%'
			},
			{
				xtype:'customtextfield',
				fieldLabel:'UpdateCount',
				hidden:true,
				labelWidth:180,
				name:'updateCount',
				anchor:'70%'
			},
			{
				xtype:'customtextfield',
				fieldLabel:'IsDeleted',
				hidden:true,
				labelWidth:180,
				name:'deleted',
				anchor:'70%'
			},
			/*eof the hidden field*/
	       {
				xtype:'combo',
				fieldLabel:'Holiday',
				maxLength:128,
				maxWidth:400,
				allowBlank:false,
				labelWidth:100,
				bind:{
					store:'{holidayList}'
				},
				queryMode:'local',
				valueField:'id',
				displayField:'value',
				name:'holidayName',
				reference:'holidayNameCmb',
				anchor:'70%',
				listeners:{
					change:'onHolidaySelect'
				}
	       },
	       {
	   		xtype : 'fieldcontainer',
	   		layout : 'hbox',
	   		anchor : '80%',
	   		items : [ {
	   			xtype : 'displayfield',
	   			fieldLabel : 'Last updated By',
	   			name : 'updateUser'
	   		}, {
	   			xtype : 'tbspacer',
	   			width : '2%'
	   		}, {
	   			xtype : 'label',
	   			text : ' @ '
	   		}, {
	   			xtype : 'tbspacer',
	   			width : '2%'
	   		}, {
	   			xtype : 'displayfield',
	   			fieldLabel : '',
	   			name : 'updateDatetime'
	   		} ]
	   	}
	       ]
});