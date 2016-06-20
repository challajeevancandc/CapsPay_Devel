Ext.define('Ext.overrides.form.field.ComboBox', {
    override: 'Ext.form.field.ComboBox',
    getValue: function() {
        // If the user has not changed the raw field value since a value was selected from the list,
        // then return the structured value from the selection. If the raw field value is different
        // than what would be displayed due to selection, return that raw value.
        var me = this,
          store = me.getStore(),
          picker = me.picker,
          rawValue = me.getRawValue(),
          //current value of text field
          value = me.value;
        //stored value from last selection or setValue() call
        // getValue may be called from initValue before a valid store is bound - may still be the default empty one.
        // Also, may be called before the store has been loaded.
        // In these cases, just return the value.
        // In other cases, check that the rawValue matches the selected records.
        // PATCH, checking for store variable before using it
        if (store && !store.isEmptyStore && me.getDisplayValue() !== rawValue) {
          me.displayTplData = undefined;
          if (picker) {
            // We do not need to hear about this clearing out of the value collection,
           // so suspend events.
            me.valueCollection.suspendEvents();
            picker.getSelectionModel().deselectAll();
            me.valueCollection.resumeEvents();
            me.lastSelection = null;
          }
          // If the raw input value gets out of sync in a multiple ComboBox, then we have to give up.
          // Multiple is not designed for typing *and* displaying the comma separated result of selection.
          // Same in the case of forceSelection.
          // Unless the store is not yet loaded, which case will be handled in onLoad
          if (store.isLoaded() && (me.multiSelect || me.forceSelection)) {
            value = me.value = undefined;
          }
          else {
            value = me.value = rawValue;
          }
        }
        // Return null if value is undefined/null, not falsy.
        me.value = value == null ? null : value;
        return me.value;
      }
});
