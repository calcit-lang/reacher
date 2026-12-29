
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |reacher
  :entries $ {} $ :default
    {} (:init-fn 'reacher.app.main/main!) (:reload-fn 'reacher.app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'reacher.app.schema/Op
  :files $ {}
    'reacher.app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defn comp-container (props _host-arg)
            let
                store $ ffi/read-store-prop props
                *draft $ use-checked-atom | $ fn (raw)
                  match (js-value:as-string raw)
                    (:some s) s
                    (:none) (raise "|expected string draft")
                d! $ use-dispatch
                tasks $ :tasks store
              div
                {} $ :style $ .merge ui/global ui/column
                  {} $ :padding |16px
                Some $ []
                  div
                    {} $ :style ui/row
                    Some $ []
                      input $ {}
                        :value $ :value *draft
                        :placeholder |Content
                        :style ui/input
                        :on-change $ fn (event)
                          fn-type $ Fn JsObject $ -> Unit
                          let
                              setter $ :setter *draft
                            setter $ ffi/read-input-value event
                      =< 8 0
                      button
                        {} (:style ui/button)
                          :on-click $ fn (event)
                            d! $ schema/Op :add-task $ :value *draft
                            let
                                setter $ :setter *draft
                              setter |
                        Some $ [] |Run
                  =< 8 0
                  div ({})
                    Some $ .map tasks $ fn (task)
                      wrap-comp memod-comp-task $ calcit.js/&js-object :task task :id $ :id task
          :schema $ quote $ Fn (JsNullish JsObject)
            Option $ JsNullish JsObject
            -> JsObject
            :features :js-ffi
        'comp-task $ %{} 'CodeEntry
          :code $ quote $ defn comp-task (props _host-arg)
            use-effect!
              [] $ browser/random
              fn () (println |effect) &unit
            js/console.log |task props
            let
                task $ ffi/read-task-prop props
                d! $ use-dispatch
              div
                {} $ :style $ .merge ui/row-middle
                  {} $ :margin :4px
                Some $ []
                  div $ {}
                    :style $ {}
                      :background-color $ if (:done? task) (hsl 0 0 80) |red
                      :width 24
                      :height 24
                    :on-click $ fn (e)
                      d! $ schema/Op :toggle-task $ :id task
                  =< 8 0
                  div
                    {} $ :style $ {} (:min-width 200)
                    Some $ [] $ :text task
                  =< 8 0
                  div
                    {} $ :on-click $ fn (e)
                      d! $ schema/Op :rm-task $ :id task
                    Some $ [] |rm
          :schema $ quote $ Fn (JsNullish JsObject)
            Option $ JsNullish JsObject
            -> JsObject
            :features :io :js-ffi
        'memod-comp-task $ %{} 'CodeEntry
          :code $ quote $ def memod-comp-task (re-memo comp-task)
          :schema $ quote JsObject
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.app.comp.container $ :require (respo-ui.core :as ui)
          respo-ui.core :refer $ hsl
          reacher.app.config :refer $ dev?
          reacher.core :refer $ defcomp div =< textarea span input button use-checked-atom use-dispatch use-effect! re-memo wrap-comp
          |react :as React
          js-ffi.browser :as browser
          reacher.ffi :as ffi
          reacher.app.schema :as schema
    'reacher.app.config $ %{} 'FileEntry
      :defs $ {}
        'Site $ %{} 'CodeEntry
          :code $ quote $ defstruct Site (:storage-key String)
          :schema $ quote StructDef
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site (Site :storage-key |workflow)
          :schema $ quote Site
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.app.config
    'reacher.app.main $ %{} 'FileEntry
      :defs $ {}
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store
            schema/Store :tasks $ []
          :schema $ quote $ Ref schema/Store
        'create-root-host $ %{} 'CodeEntry
          :code $ quote $ defn create-root-host (target)
            let
                create-root-fn $ js-cast createRoot $ Fn browser/DomElementHost (-> JsObject)
              js-cast (create-root-fn target) 'reacher.core/ReactRootHost
          :schema $ quote $ Fn browser/DomElementHost (-> reacher.core/ReactRootHost) (:features :js-ffi)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            let
                now $ shared/date-now-snapshot
              reset! *store $ updater @*store op (generate-id!) (:timestamp now)
              render-app!
              , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println |Running_mode: $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            match
              try-js $ js-nullish->option $ .get-item (browser/window-local-storage) (:storage-key config/site)
              (:ok raw-opt)
                match raw-opt
                  (:some raw)
                    match (try-parse-cirru-edn-as raw schema/Store)
                      (:ok stored)
                        let
                            now $ shared/date-now-snapshot
                          reset! *store $ updater @*store (schema/Op :hydrate-storage stored) (generate-id!) (:timestamp now)
                          , &unit
                      (:err message)
                        do
                          show-hud! |error $ js-value:from message
                          raise "|Invalid saved state; original storage preserved."
                  (:none) &unit
              (:err message)
                do
                  show-hud! |error $ js-value:from message
                  raise message
            render-app!
            browser/set-before-unload! $ fn (event) (persist-storage!)
            println |App_started.
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            match (browser/query-selector |.app)
              (:some el) (create-root-host el)
              (:none) (raise "|mount target .app not found")
          :schema $ quote reacher.core/ReactRootHost
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            browser/storage-set! (:storage-key config/site) (format-cirru-edn @*store)
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (render-app!)
                show-hud! |ok~ $ js-value:from |Ok
              show-hud! |error $ js-value:from build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            mount-target .render! $ wrap-comp dispatch-provider
              js-object $ |value dispatch!
              Some $ [] $ wrap-comp comp-container
                js-object $ :store @*store
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'repeat! $ %{} 'CodeEntry
          :code $ quote $ defn repeat! (duration cb)
            js/setTimeout
              fn () (cb)
                repeat! (* 1000 duration) cb
              * 1000 duration
            , &unit
          :schema $ quote $ Fn Number
            Fn $ -> Unit
            -> Unit
            :features :js-ffi
        'show-hud! $ %{} 'CodeEntry
          :code $ quote $ defn show-hud! (kind message)
            let
                hud-fn $ js-cast hud! $ Fn String JsValue (-> Unit)
              hud-fn kind message
              , &unit
          :schema $ quote $ Fn String JsValue (-> Unit) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.app.main $ :require
          reacher.app.comp.container :refer $ comp-container
          reacher.app.updater :refer $ updater
          reacher.app.schema :as schema
          reacher.app.config :as config
          reacher.core :refer $ render! wrap-comp dispatch-provider
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          |react-dom/client :refer $ createRoot
          js-ffi.browser :as browser
          js-ffi.shared :as shared
    'reacher.app.schema $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:add-task String) (:rm-task String) (:toggle-task String) (:hydrate-storage reacher.app.schema/Store)
          :schema $ quote EnumDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :tasks $ List reacher.app.schema/Task
          :schema $ quote StructDef
        'Task $ %{} 'CodeEntry
          :code $ quote $ defstruct Task (:id String) (:time Number) (:done? Bool) (:text String)
          :schema $ quote StructDef
        'decode-store $ %{} 'CodeEntry
          :doc "|Decode persisted wire data by checking every task field and reconstructing local Task/Store values. Serialized Struct origin is not preserved; Struct names are not identity or authorization at this boundary. Component props still require local nominal values."
          :code $ quote $ defn decode-store (data)
            match (try-struct->map data)
              (:some fields)
                match (get fields :tasks)
                  (:some tasks)
                    match
                      try-decode-map-as tasks $ List reacher.app.schema/Task
                      (:ok decoded-tasks)
                        Some $ Store :tasks decoded-tasks
                      (:err _) None
                  (:none) None
              (:none)
                match (try-decode-map-as data reacher.app.schema/Store)
                  (:ok store) (Some store)
                  (:err _) None
          :schema $ quote $ Fn Input
            -> $ Option Store
            :generics Input
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-to-store)
              :code $ quote $ assert=
                Some $ Store :tasks $ []
                  Task :id |fixture :text |draft :time 1 :done? false
                decode-store $ {} $ :tasks
                  [] $ {} (:id |fixture) (:text |draft) (:time 1) (:done? false)
            %{} 'TestEntry (:name |requires-task-list)
              :code $ quote $ do
                assert= None $ decode-store $ {}
                assert= None $ decode-store $ {} (:tasks |invalid)
            %{} 'TestEntry (:name |rejects-invalid-task-fields)
              :code $ quote $ let
                  task $ {} (:id |fixture) (:text |draft) (:time 1) (:done? false)
                assert= None $ decode-store $ {}
                  :tasks $ [] $ dissoc task :text
                assert= None $ decode-store $ {}
                  :tasks $ [] $ assoc task :id 0
                assert= None $ decode-store $ {}
                  :tasks $ [] $ assoc task :text false
                assert= None $ decode-store $ {}
                  :tasks $ [] $ assoc task :time |bad
                assert= None $ decode-store $ {}
                  :tasks $ [] $ assoc task :done? 0
        'decode-task $ %{} 'CodeEntry
          :code $ quote $ defn decode-task (data)
            match (try-struct->map data)
              (:some fields)
                match (try-decode-map-as fields reacher.app.schema/Task)
                  (:ok task) (Some task)
                  (:err _) None
              (:none)
                match (try-decode-map-as data reacher.app.schema/Task)
                  (:ok task) (Some task)
                  (:err _) None
          :schema $ quote $ Fn Input
            -> $ Option Task
            :generics Input
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |accepts-struct-task)
            :code $ quote $ assert=
              Some $ Task :id |fixture :text |draft :time 1 :done? false
              decode-task $ Task :id |fixture :text |draft :time 1 :done? false
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.app.schema
    'reacher.app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:add-task text)
                reacher.app.schema/Store :tasks $ .append (:tasks store)
                  reacher.app.schema/Task :id op-id :time op-time :done? false :text text
              (:rm-task task-id)
                reacher.app.schema/Store :tasks $ .filter (:tasks store)
                  fn (task)
                    not= task-id $ :id task
              (:toggle-task task-id)
                reacher.app.schema/Store :tasks $ .map (:tasks store)
                  fn (task)
                    if
                      = task-id $ :id task
                      update task :done? not
                      , task
              (:hydrate-storage data) data
          :schema $ quote $ Fn reacher.app.schema/Store reacher.app.schema/Op String Number (-> reacher.app.schema/Store)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.app.updater $ :require
    'reacher.core $ %{} 'FileEntry
      :defs $ {}
        '=< $ %{} 'CodeEntry
          :code $ quote $ defn =< (w h)
            js-ffi.contract/expect-object |React.=< $ match (js-nullish->option w)
              (:some w-val)
                match w-val
                  (Number n)
                    React/createElement |div $ js-object $ |style
                      js-object $ |width n
                  (String _)
                    React/createElement |div $ js-object $ |style
                      js-object $ |height h
              (:none)
                React/createElement |div $ js-object $ |style
                  js-object $ |height h
          :schema $ quote $ Fn (JsNullish SpacerSize) (JsNullish SpacerSize) (-> JsObject) (:features :js-ffi)
        'CheckedStateRef $ %{} 'CodeEntry
          :code $ quote $ defstruct CheckedStateRef (:generics T) (:value T)
            :setter $ Fn T $ -> Unit
            :updater $ Fn
              Fn T $ -> T
              -> Unit
          :schema $ quote StructDef
        'JsKeyArrayHost $ %{} 'CodeEntry
          :code $ quote $ deftrait JsKeyArrayHost (:length 'Number)
            .includes $ Fn reacher.core/JsKeyArrayHost String $ -> Bool
            .every $ Fn reacher.core/JsKeyArrayHost
              Fn String Number reacher.core/JsKeyArrayHost $ -> Bool
              -> Bool
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} (:every |every) (:includes |includes)
          :schema $ quote Trait
        'KeywordOrString $ %{} 'CodeEntry
          :code $ quote $ defunion KeywordOrString Tag String
          :schema $ quote UnionDef
        'ReactRootHost $ %{} 'CodeEntry
          :code $ quote $ deftrait ReactRootHost
            .render! $ Fn reacher.core/ReactRootHost JsObject $ -> Unit
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :render! |render
          :schema $ quote Trait
        'ReflectHost $ %{} 'CodeEntry
          :code $ quote $ deftrait ReflectHost
            .get $ Fn reacher.core/ReflectHost JsObject K
              -> $ JsNullish JsObject
              :generics K
          :ffi $ {} (:backend :js) (:kind :external-object)
          :schema $ quote Trait
        'SpacerSize $ %{} 'CodeEntry
          :code $ quote $ defunion SpacerSize Number String
          :schema $ quote UnionDef
        'StateRef $ %{} 'CodeEntry
          :code $ quote $ defstruct StateRef (:generics T) (:value JsValue)
            :setter $ Fn T $ -> Unit
          :schema $ quote StructDef
        'a $ %{} 'CodeEntry
          :code $ quote $ defn a (props children)
            create-element |a props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'button $ %{} 'CodeEntry
          :code $ quote $ defn button (props children)
            create-element |button props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'canvas $ %{} 'CodeEntry
          :code $ quote $ defn canvas (props children)
            create-element |canvas props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'context-of-dispatch $ %{} 'CodeEntry
          :code $ quote $ def context-of-dispatch (create-dispatch-context)
          :schema $ quote JsObject
        'create-dispatch-context $ %{} 'CodeEntry
          :code $ quote $ defn create-dispatch-context ()
            contract/expect-object |React.createContext $ React/createContext $ fn (op)
              fn-type $ Fn *dispatch-op (-> Unit) (:features :io)
              println |missing_dispatch_function op
          :schema $ quote $ Fn (-> JsObject) (:features :io :js-ffi)
        'create-element $ %{} 'CodeEntry
          :code $ quote $ defn create-element (tag props children)
            let
                apply-fn $ js-cast js/Reflect.apply $ Fn JsCallable JsObject JsValue (-> JsObject)
                create-fn $ js-callable $ contract/expect-function |React.createElement React/createElement
                args $ .concat
                  []
                    js-value:from $ reacher.util.str/scalar-string tag
                    js-value:from $ transform-props props
                  .map children $ fn (child) (js-value:from child)
              js-ffi.contract/expect-object |React.create-element $ apply-fn create-fn (calcit.js/&js-object)
                js-value:from $ calcit.js/to-js-data args
          :schema $ quote $ Fn reacher.util.str/TextScalar (Map Tag P) (List Child) (-> JsObject) (:generics P Child) (:features :js-ffi)
        'dispatch-provider $ %{} 'CodeEntry
          :code $ quote $ def dispatch-provider
            contract/expect-object |React.Context.Provider $ contract/object-field |React.Context context-of-dispatch |Provider
          :schema $ quote JsObject
        'div $ %{} 'CodeEntry
          :code $ quote $ defn div (props children)
            create-element |div props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'img $ %{} 'CodeEntry
          :code $ quote $ defn img (props children)
            create-element |img props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'input $ %{} 'CodeEntry
          :code $ quote $ defn input (props children)
            create-element |input props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'map-strip-keyword $ %{} 'CodeEntry
          :code $ quote $ defn map-strip-keyword (xs)
            .map xs $ fn (x)
              match x
                (Tag k) (to-string k)
                (String text) text
          :schema $ quote $ Fn (List KeywordOrString)
            -> $ List String
        'object-keys-host $ %{} 'CodeEntry
          :code $ quote $ defn object-keys-host (value)
            js-cast (js/Object.keys value) 'reacher.core/JsKeyArrayHost
          :schema $ quote $ Fn JsObject (-> JsKeyArrayHost) (:features :js-ffi)
        'pre $ %{} 'CodeEntry
          :code $ quote $ defn pre (props children)
            create-element |pre props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'props-equal $ %{} 'CodeEntry
          :code $ quote $ defn props-equal (prev next)
            let
                p-fields $ object-keys-host prev
                n-fields $ object-keys-host next
              if
                = (p-fields :length) (n-fields :length)
                p-fields .every $ fn (k idx parent)
                  and (n-fields .includes k)
                    &= (contract/object-field |props.prev prev k) (contract/object-field |props.next next k)
                , false
          :schema $ quote $ Fn JsObject JsObject (-> Bool) (:features :js-ffi)
        're-memo $ %{} 'CodeEntry
          :code $ quote $ defn re-memo (c)
            js-ffi.contract/expect-object |React.re-memo $ React/memo c props-equal
          :schema $ quote $ Fn
            Fn (JsNullish JsObject)
              Option $ JsNullish JsObject
              -> R
              :features :io
            -> JsObject
            :generics R
            :features :js-ffi
        'render! $ %{} 'CodeEntry
          :code $ quote $ defn render! (target el) (ReactDOM/render el target) &unit
          :schema $ quote $ Fn JsObject JsObject (-> Unit) (:features :js-ffi)
        'span $ %{} 'CodeEntry
          :code $ quote $ defn span (props children)
            create-element |span props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'tag* $ %{} 'CodeEntry
          :code $ quote $ defn tag* (name props children)
            create-element name props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn reacher.util.str/TextScalar (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'textarea $ %{} 'CodeEntry
          :code $ quote $ defn textarea (props children)
            create-element |textarea props $ match children
              (:some xs) xs
              (:none) ([])
          :schema $ quote $ Fn (Map Tag P)
            Option $ List Child
            -> JsObject
            :generics P Child
            :features :js-ffi
        'transform-props $ %{} 'CodeEntry
          :code $ quote $ defn transform-props (props)
            js-ffi.contract/expect-object |React.transform-props $ if (js-nullish? props) (calcit.js/&js-object)
              -> props
                filter-map-kv $ fn (k v)
                  if (= :style k)
                    MapEntryDecision :keep |style $ match
                      try-decode-map-as v $ Map Tag reacher.util.str/TextScalar
                      (:ok s)
                        if (empty? s) (js-value:from |)
                          js-value:from $ -> s
                            filter-map-kv $ fn (style-key style-value)
                              let
                                  prop $ dashed->camel $ reacher.util.str/scalar-text style-key
                                MapEntryDecision :keep prop $ get-style-value style-value prop
                            calcit.js/to-js-data
                      (:err _) (js-value:from |)
                    MapEntryDecision :keep
                      dashed->camel $ reacher.util.str/scalar-text k
                      match
                        js-value:as-callable $ js-value:from v
                        (:some _) (js-value:from v)
                        (:none)
                          js-value:from $ reacher.util.str/scalar-string v
                calcit.js/to-js-data
          :schema $ quote $ Fn (Map Tag P) (-> JsObject) (:generics P) (:features :js-ffi) (:open :decode)
        'use-atom $ %{} 'CodeEntry
          :code $ quote $ defn use-atom (v)
            let
                r $ js-cast js/Reflect ReflectHost
                xs $ contract/expect-object |React.useState $ React/useState v
                state $ js-value:from $ r .get xs 0
                raw-setter $ js-cast
                  contract/expect-function |React.useState[1] $ r .get xs 1
                  Fn JsValue $ -> Unit
              StateRef :value state :setter $ fn (next)
                raw-setter $ js-value:from next
                , &unit
          :schema $ quote $ Fn T
            -> $ StateRef T
            :generics T
            :features :js-ffi
        'use-checked-atom $ %{} 'CodeEntry
          :doc "|Decode the React value into T and expose a typed setter for ordinary T values plus a typed functional updater (Fn T (-> T)). Function-valued initial values and updates are rejected so React cannot misinterpret them as lazy initializers or updater callbacks."
          :code $ quote $ defn use-checked-atom (initial decode)
            when
              .some? $ js-value:as-callable $ js-value:from initial
              raise |Function-valued-state-is-not-supported
            let
                r $ js-cast js/Reflect ReflectHost
                xs $ contract/expect-object |React.useState $ React/useState (js-value:from initial)
                state $ js-value:from $ r .get xs 0
                raw-fn $ contract/expect-function |React.useState[1] $ r .get xs 1
                raw-setter $ js-cast raw-fn $ Fn JsValue (-> Unit)
                raw-updater $ js-cast raw-fn $ Fn
                  Fn JsValue $ -> JsValue
                  -> Unit
                value $ decode state
                setter $ fn (next)
                  when
                    .some? $ js-value:as-callable $ js-value:from next
                    raise |Function-valued-state-is-not-supported
                  raw-setter $ js-value:from next
                  , &unit
                updater $ fn (update-fn)
                  raw-updater $ fn (prev-raw)
                    let
                        prev $ decode prev-raw
                        next $ update-fn prev
                      when
                        .some? $ js-value:as-callable $ js-value:from next
                        raise |Function-valued-state-is-not-supported
                      js-value:from next
                  , &unit
              CheckedStateRef :value value :setter setter :updater updater
          :schema $ quote $ Fn T
            Fn JsValue $ -> T
            -> $ CheckedStateRef T
            :generics T
            :features :js-ffi
        'use-checked-atom-lazy $ %{} 'CodeEntry
          :doc "|Initialize React state lazily with init-fn (Fn (-> T)), decode the React value into T, and expose typed :value, :setter, and :updater. Function-valued state values returned by init-fn or updates are rejected."
          :code $ quote $ defn use-checked-atom-lazy (init-fn decode)
            let
                r $ js-cast js/Reflect ReflectHost
                xs $ contract/expect-object |React.useState $ React/useState
                  fn () $ let
                      initial $ init-fn
                    when
                      .some? $ js-value:as-callable $ js-value:from initial
                      raise |Function-valued-state-is-not-supported
                    js-value:from initial
                state $ js-value:from $ r .get xs 0
                raw-fn $ contract/expect-function |React.useState[1] $ r .get xs 1
                raw-setter $ js-cast raw-fn $ Fn JsValue (-> Unit)
                raw-updater $ js-cast raw-fn $ Fn
                  Fn JsValue $ -> JsValue
                  -> Unit
                value $ decode state
                setter $ fn (next)
                  when
                    .some? $ js-value:as-callable $ js-value:from next
                    raise |Function-valued-state-is-not-supported
                  raw-setter $ js-value:from next
                  , &unit
                updater $ fn (update-fn)
                  raw-updater $ fn (prev-raw)
                    let
                        prev $ decode prev-raw
                        next $ update-fn prev
                      when
                        .some? $ js-value:as-callable $ js-value:from next
                        raise |Function-valued-state-is-not-supported
                      js-value:from next
                  , &unit
              CheckedStateRef :value value :setter setter :updater updater
          :schema $ quote $ Fn
            Fn $ -> T
            Fn JsValue $ -> T
            -> $ CheckedStateRef T
            :generics T
            :features :js-ffi
        'use-dispatch $ %{} 'CodeEntry
          :code $ quote $ defn use-dispatch ()
            let
                dispatch $ js-value:from $ React/useContext context-of-dispatch
              match (js-value:as-callable dispatch)
                (:some callable)
                  let
                      host $ js-cast callable $ Fn JsValue (-> Unit)
                    fn (op)
                      host $ js-value:from op
                      , &unit
                (:none) (raise "|React dispatch context expects a function")
          :schema $ quote $ Fn
            -> $ Fn *dispatch-op $ -> Unit
            :features :js-ffi
        'use-effect! $ %{} 'CodeEntry
          :code $ quote $ defn use-effect! (params f)
            React/useEffect f $ calcit.js/to-js-data params
            , &unit
          :schema $ quote $ Fn (List Dependency)
            Fn $ -> Unit
            -> Unit
            :generics Dependency
            :features :js-ffi
        'wrap-comp $ %{} 'CodeEntry
          :code $ quote $ defn wrap-comp (f props children)
            let
                apply-fn $ js-cast js/Reflect.apply $ Fn JsCallable JsObject JsValue (-> JsObject)
                create-fn $ js-callable $ contract/expect-function |React.createElement React/createElement
                child-list $ match children
                  (:some xs) xs
                  (:none) ([])
                args $ .concat
                  [] (js-value:from f) (js-value:from props)
                  .map child-list $ fn (child) (js-value:from child)
              js-ffi.contract/expect-object |React.wrap-comp $ apply-fn create-fn (calcit.js/&js-object)
                js-value:from $ calcit.js/to-js-data args
          :schema $ quote $ Fn Component Props
            Option $ List Child
            -> JsObject
            :generics Component Props Child
            :features :js-ffi
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.core $ :require (|react :as React) (|react-dom :as ReactDOM)
          reacher.util.str :refer $ get-style-value dashed->camel
          js-ffi.contract :as contract
    'reacher.ffi $ %{} 'FileEntry
      :defs $ {}
        'read-input-value $ %{} 'CodeEntry
          :code $ quote $ defn read-input-value (event)
            let
                target $ contract/expect-object |event.target $ contract/object-field |event event |target
              contract/expect-string |event.target.value $ contract/object-field |event.target target |value
          :schema $ quote $ Fn JsObject (-> String) (:features :js-ffi)
        'read-store-prop $ %{} 'CodeEntry
          :code $ quote $ defn read-store-prop (props)
            let
                value $ contract/object-field |component.props props |store
              match (try-struct->map value)
                (:some _)
                  struct-match value (reacher.app.schema/Store store store)
                    _ _ $ raise |JS_FFI_contract_violation:_component.props.store_expected_Store
                (:none)
                  raise |JS_FFI_contract_violation:_component.props.store_expected_Store
          :schema $ quote $ Fn (JsNullish JsObject) (-> reacher.app.schema/Store) (:features :js-ffi) (:open :decode)
          :tests $ [] $ %{} 'TestEntry
            :expect-trap |JS_FFI_contract_violation:_component.props.store_expected_Store
            :name |reject-task-as-store
            :code $ quote $ read-store-prop
              js-object $ :store $ reacher.app.schema/Task :id |t :time 0 :done? false :text |x
        'read-task-prop $ %{} 'CodeEntry
          :code $ quote $ defn read-task-prop (props)
            let
                value $ contract/object-field |component.props props |task
              match (try-struct->map value)
                (:some _)
                  struct-match value (reacher.app.schema/Task task task)
                    _ _ $ raise |JS_FFI_contract_violation:_component.props.task_expected_Task
                (:none)
                  raise |JS_FFI_contract_violation:_component.props.task_expected_Task
          :schema $ quote $ Fn (JsNullish JsObject) (-> reacher.app.schema/Task) (:features :js-ffi) (:open :decode)
          :tests $ [] $ %{} 'TestEntry
            :expect-trap |JS_FFI_contract_violation:_component.props.task_expected_Task
            :name |reject-store-as-task
            :code $ quote $ read-task-prop
              js-object $ :task $ reacher.app.schema/Store :tasks ([])
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.ffi $ :require (js-ffi.contract :as contract)
    'reacher.util.str $ %{} 'FileEntry
      :defs $ {}
        'RegexHost $ %{} 'CodeEntry
          :code $ quote $ deftrait RegexHost
            .test $ Fn reacher.util.str/RegexHost String $ -> Bool
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
            :names $ {} $ :test |test
          :schema $ quote Trait
        'TextScalar $ %{} 'CodeEntry
          :code $ quote $ defunion TextScalar String Tag Number Bool Symbol
          :schema $ quote UnionDef
        'create-regex-host $ %{} 'CodeEntry
          :code $ quote $ defn create-regex-host (pattern flags)
            js-cast (calcit.js/new js/RegExp pattern flags) 'reacher.util.str/RegexHost
          :schema $ quote $ Fn String String (-> RegexHost) (:features :js-ffi)
        'dashed->camel $ %{} 'CodeEntry
          :code $ quote $ defn dashed->camel (x)
            shared/regex-replace-with x
              shared/regex-create "|-([a-z])" $ Some |g
              fn (m)
                match
                  nth (:groups m) 0
                  (:some opt)
                    match opt
                      (:some ch)
                        .to-upper-case $ js-string ch
                      (:none) (:text m)
                  (:none) (:text m)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'dashed-letter-pattern $ %{} 'CodeEntry
          :code $ quote $ def dashed-letter-pattern (create-regex-host |-[a-z] |g)
          :schema $ quote RegexHost
        'escape-html $ %{} 'CodeEntry
          :code $ quote $ defn escape-html (text)
            let
                a $ .replace (js-string text) "|\"" |&quot;
                b $ .replace (js-string a) |< |&lt;
                c $ .replace (js-string b) |> |&gt;
              .replace (js-string c) &newline |&#13;&#10;
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'get-style-value $ %{} 'CodeEntry
          :code $ quote $ defn get-style-value (x prop)
            match x
              (String s) s
              (Tag t) (to-string t)
              (Number n)
                if (pattern-non-dimension-props .test prop) (str n) (str n |px)
              (Bool b) (to-string b)
              (Symbol s) (to-string s)
          :schema $ quote $ Fn TextScalar String (-> String) (:features :js-ffi)
        'pattern-non-dimension-props $ %{} 'CodeEntry
          :code $ quote $ def pattern-non-dimension-props
            create-regex-host "|acit|ex(?:s|g|n|p|$)|rph|grid|ows|mnc|ntw|ine[ch]|zoo|^ord|itera" |i
          :schema $ quote RegexHost
        'scalar-string $ %{} 'CodeEntry
          :code $ quote $ defn scalar-string (value)
            match
              try-decode-map-as value $ Option reacher.util.str/TextScalar
              (:ok opt)
                match opt
                  (:some scalar) (scalar-text scalar)
                  (:none) |
              (:err _) (raise "|expected scalar text")
          :schema $ quote $ Fn T (-> String) (:generics T) (:open :decode)
        'scalar-text $ %{} 'CodeEntry
          :code $ quote $ defn scalar-text (value)
            match value
              (String s) s
              (Tag x) (to-string x)
              (Number x) (to-string x)
              (Bool x) (to-string x)
              (Symbol x) (to-string x)
          :schema $ quote $ Fn TextScalar (-> String)
        'style->string $ %{} 'CodeEntry
          :code $ quote $ defn style->string (styles)
            -> (&map:to-list styles)
              .map $ fn (entry)
                let[] (k value) entry $ let
                    style-name $ reacher.util.str/scalar-text k
                    v $ dbg $ get-style-value value (dashed->camel style-name)
                  str style-name |: (escape-html v) |;
              join-string |
          :schema $ quote $ Fn (Map Tag TextScalar) (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reacher.util.str $ :require (js-ffi.contract :as contract) (js-ffi.shared :as shared)
