Ext.define('CapsPay.view.common.ComboGrid', {
    extend: 'Ext.form.ComboBox',
    requires: [
	'Ext.grid.Panel'
    ],
    xtype: 'combogrid',

/*    // copied from ComboBox 
    createPicker: function() {
        var me = this,
        picker,
        menuCls = Ext.baseCSSPrefix + 'menu',
        opts = Ext.apply({
            selModel: {
                mode: me.multiSelect ? 'SIMPLE' : 'SINGLE'
            },
            floating: true,
            hidden: true,
            ownerCt: me.ownerCt,
            cls: me.el.up('.' + menuCls) ? menuCls : '',
            store: me.store,
            displayField: me.displayField,
            focusOnToFront: false,
            pageSize: me.pageSize
        }, me.listConfig, me.defaultListConfig);

	// NOTE: we simply use a grid panel
        //picker = me.picker = Ext.create('Ext.view.BoundList', opts);
	picker = me.picker = Ext.create('Ext.grid.Panel', opts);

	// hack: pass getNode() to the view
	picker.getNode = function() {
	    picker.getView().getNode(arguments);
	};

        me.mon(picker, {
            itemclick: me.onItemClick,
            refresh: me.onListRefresh,
            scope: me
        });

        me.mon(picker.getSelectionModel(), {
            selectionChange: me.onListSelectionChange,
            scope: me
        });

        return picker;
    }*/
    
	
createPicker: function() {
   /* var me = this,
        picker,
        pickerCfg = Ext.apply({
            xtype: 'grid',
            id: me.pickerId,
            pickerField: me,
            selectionModel: me.pickerSelectionModel,
            floating: true,
            hidden: true,
            store: me.getPickerStore(),
            displayField: me.displayField,
            preserveScrollOnRefresh: true,
            pageSize: me.pageSize,
            tpl: me.tpl
        }, me.listConfig, me.defaultListConfig);

    picker = me.picker = Ext.widget(pickerCfg);*/
    var me = this,
    picker,
    menuCls = Ext.baseCSSPrefix + 'menu',
    opts = Ext.apply({
        selModel: {
            mode: me.multiSelect ? 'SIMPLE' : 'SINGLE'
        },
        floating: true,
        hidden: true,
        ownerCt: me.ownerCt,
        cls: me.el.up('.' + menuCls) ? menuCls : '',
        store: me.store,
        displayField: me.displayField,
        focusOnToFront: false,
        pageSize: me.pageSize
    }, me.listConfig, me.defaultListConfig);

// NOTE: we simply use a grid panel
    //picker = me.picker = Ext.create('Ext.view.BoundList', opts);
picker = me.picker = Ext.create('Ext.grid.Panel', opts);
  
picker.getNode = function() {
    picker.getView().getNode(arguments);
};

   /* me.on(picker, {
        itemclick: me.onItemClick,
        refresh: me.onListRefresh,
        scope: me
    });

    me.on(picker.getSelectionModel(), {
        selectionChange: me.onListSelectionChange,
        scope: me
    });*/

    return picker;


   /* if (me.pageSize) {
        picker.pagingToolbar.on('beforechange', me.onPageChange, me);
    }

    // We limit the height of the picker to fit in the space above
    // or below this field unless the picker has its own ideas about that.
    if (!picker.initialConfig.maxHeight) {
        picker.on({
            beforeshow: me.onBeforePickerShow,
            scope: me
        });
    }
    picker.getSelectionModel().on({
        beforeselect: me.onBeforeSelect,
        beforedeselect: me.onBeforeDeselect,
        focuschange: me.onFocusChange,
        scope: me
    });

    picker.getNavigationModel().navigateOnSpace = false;

    return picker;*/
}/*,onListRefresh : function() {
	debugger;
	this.alignPicker();
	this.syncSelection();
},
onItemClick : function(picker, record) {
	debugger;
	
	 * If we're doing single selection, the selection change
	 * events won't fire when clicking on the selected
	 * element. Detect it here.
	 
	var me = this, lastSelection = me.lastSelection, valueField = me.valueField, selected;

	if (!me.multiSelect && lastSelection) {
		selected = lastSelection[0];
		if (record.get(valueField) === selected.get(valueField)) {
			me.collapse();
		}
	}
},
onListSelectionChange : function(list, selectedRecords) {
	debugger;
	var me = this;
	// Only react to selection if it is not called from
	// setValue, and if our list is
	// expanded (ignores changes to the selection model
	// triggered elsewhere)
	if (!me.ignoreSelection && me.isExpanded) {
		if (!me.multiSelect) {
			Ext.defer(me.collapse, 1, me);
		}
		me.setValue(selectedRecords, false);
		if (selectedRecords.length > 0) {
			me.fireEvent('select', me, selectedRecords);
		}
		me.inputEl.focus();
	}
}*/

});