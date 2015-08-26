/**
 * (west region)Left hand navigation view
 * @author kshahu
 */

Ext.define('CapsPay.view.navigation.NavPanel',{
	extend:'Ext.panel.Panel',
	requires:['Ext.panel.Panel','Ext.tree.Panel','CapsPay.view.navigation.NavPanelController'],
	xtype:'navpanel',
	title : 'Navigation',
	controller:'navpanelctrl',
	layout:{
		type:'vbox',
		align:'stretch'
	},
	//border:true,
	tbar:['->',{
		xtype:'combo',
		fieldLabel:'Theme',
		labelSeparator : '',
		cls : 'tbLblCls',
		valueField:'value',
		width:'100%',
		displayField:'name',
		labelWidth:50,
		reference:'themeCmb',
		bind:{
			store:'{themesList}'
		},
		listeners:{
			select:'onThemeChange',
			afterrender:'onThemeComboRender'
		}
	}],
	items:[{
		xtype:'treepanel',
		useArrows: true,
		flex:1,
		rootVisible :  false,
		//border:true,
		reference : 'treeMenuList',
		autoScroll:true,
		 dockedItems: [{
		        xtype: 'toolbar',
		        dock: 'top',
		        border:true,
		       // style:'border:1px solid red !important;',
		        layout:{
		        type:'hbox'	,
		        pack:'start',
		        align:'stretch'
		        },
		        defaults:{
		    		//labelStyle:'width:80px !important;'//,
		    		labelWidth:25
		    	},
		        items: [
		                /*{
		                	xtype:'button',
		                	iconCls:'filter-icon',
		                	enableToggle:true,
		                	tooltip:'Tree filtering is currently OFF<br/> Click to turn tree filtering <b>ON</b>',
		                	listeners:{
		                		toggle:'onMenuFilterClick'
		                	}
		                },*/
		                {
							xtype:'customtextfield',
							flex:1,
							width:'100%',
							emptyText:'Search...',
							labelWidth:80,
							triggers: {
							        clearImg: {
							            cls: 'x-form-clear-trigger',
							            handler:'resetMenuList'
							        }
							    },
							 listeners: {
						            change: 'filterMenuList',
						            buffer: 250
						        }
						},
						{
							xtype:'button',
							tooltip:'Collapse All',
							iconCls:'collapse-icon',
							pressed:true,
							enableToggle:true,
							listeners:{
		                		toggle:'expandAndCollapseMenuList'
		                	}
						}
						/*{
							xtype:'button',
							tooltip:'Expand All',
							iconCls:'expand-icon',
							handler:'expandAllOnClick'
						},
						{
							xtype:'button',
							tooltip:'Collapse All',
							iconCls:'collapse-icon',
							handler:'collapseAllOnClick'
						}*/
						]
		    }],
		bind:{
			store:'{navigationMenuList}'
		},
		listeners:{
			itemclick:'onNavMenuItemClick'
		}
	}]
	
});