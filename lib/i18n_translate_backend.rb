module I18n
  module Backend
    module I18nTranslateBackend

        def load_file(filename)
          @current_filename = filename
          super(filename)
        end

        def store_translations(locale, data, options = {})
          if data.is_a?(Hash)
            deep_add_metadata(data, :filename => @current_filename)
            super
          end
        end

        def translate(locale, key, options = {})
          if entry = super(locale, key, options)
            entry_with_metadata = lookup(locale, key, options[:scope], options)
            if (metadata = entry_with_metadata.instance_variable_get(:@metadata)).present?
              entry = entry.dup if entry.frozen?
              entry.instance_variable_set(:@metadata, metadata)
            end
          end
          entry
        end

        protected

        def deep_add_metadata value, metadata
          value.each_pair do |_key, v|
            v = deep_add_metadata(v, metadata) if v.is_a?(Hash)
            begin
              v.instance_variable_set(:@metadata, metadata.clone)
            rescue RuntimeError, TypeError
              # Ruby 2.3 does not allow instance variables on immediate values
              # like Integer, true, false, nil, or symbols.
            end
          end
        end
    end
  end
end
