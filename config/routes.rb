# rubocop:disable Metrics/BlockLength
Rails.application.routes.draw do
  post 'auth/sessions/create', to: 'auth/sessions#create'
  scope '(:locale)', locale: /#{I18n.available_locales.join('|')}/ do
    root 'dashboard#index'

    get 'login', to: 'auth/sessions#new'
    get 'logout', to: 'auth/sessions#destroy'

    match '/auth/oidc/callback', via: %i[get post], to: 'auth/oidc#callback'
    match '/auth/oidc/cancel', via: %i[get post delete], to: 'auth/oidc#cancel',
                               as: :oidc_cancel

    # Failure mechanism for OmniAuth: if a strategy fails for
    # any reason this endpoint will be invoked. The default behavior
    # is to redirect to `/auth/failure` except in the case of
    # a development `RACK_ENV`, in which case an exception will
    # be raised.
    get '/auth/failure', to: 'auth/oidc#cancel'

    get 'dashboard', to: 'dashboard#index', as: :dashboard

    post 'domains/update', to: 'domains#update', as: :update_domain
    put 'domain/auto_renew', to: 'domains#update_auto_renew', as: :domain_auto_renew
    get 'domains/delete', to: 'domains#delete', as: :delete_domain
    get 'domain', to: 'domains#show', as: :domain
    put 'domain/regenerate_transfer_code', to: 'domains#regenerate_transfer_code', as: :domain_regenerate_transfer_code
    get 'domain/edit', to: 'domains#edit', as: :edit_domain
    get 'domain_transfers/new', to: 'domains#new_transfer', as: :new_domain_transfer
    get 'domains/new_renewal', to: 'domains#new_renewal', as: :new_domain_renewal
    get 'domains/new_bulk_change', to: 'domains#new_bulk_change', as: :new_domain_bulk_change
    post 'domains/transfer', to: 'domains#transfer', as: :domain_transfer
    post 'domains/renew', to: 'domains#renew', as: :domain_renew
    delete 'domains/destroy', to: 'domains#destroy', as: :destroy_domain
    delete 'domain/cancel_pending_update', to: 'domains#cancel_pending_update',
                                           as: :domain_cancel_pending_update
    post 'domain/resend_pending_notification', to: 'domains#resend_pending_notification',
                                               as: :domain_resend_pending_notification
    resources :domains, except: %i[destroy update show edit]

    resources :bulk_change, only: %i[show update], controller: 'steps_controllers/bulk_change'
    get 'steps_controllers/bulk_change/cancel', to: 'steps_controllers/bulk_change#cancel',
                                                as: :cancel_wizard
    post 'bulk_actions/contact_replace', to: 'bulk_actions#contact_replace',
                                         as: :contact_bulk_replace
    post 'bulk_actions/admin_contact_replace', to: 'bulk_actions#admin_contact_replace',
                                               as: :admin_contact_bulk_replace
    post 'bulk_actions/nameserver_change', to: 'bulk_actions#nameserver_change',
                                           as: :nameserver_bulk_change
    post 'bulk_actions/domain_renew', to: 'bulk_actions#domain_renew',
                                      as: :domain_bulk_renew

    get 'contacts/search(/:id)', to: 'contacts#search'
    get 'contact', to: 'contacts#show', as: :contact
    get 'contact/edit', to: 'contacts#edit', as: :edit_contact
    post 'contacts/update', to: 'contacts#update', as: :update_contact
    get 'contact/delete', to: 'contacts#delete', as: :delete_contact
    delete 'contacts/destroy', to: 'contacts#destroy', as: :destroy_contact
    post 'contact/copy', to: 'contacts#copy', as: :copy_contact
    post 'contact/verify', to: 'contacts#verify', as: :verify_contact
    post 'contact/approve_verification', to: 'contacts#approve_verification', as: :approve_verification_contact
    post 'contact/reject_verification', to: 'contacts#reject_verification', as: :reject_verification_contact
    get 'contact/download_poi', to: 'contacts#download_poi', as: :download_poi_contact
    resources :contacts, except: %i[destroy update show edit]

    get 'invoices/:id/download', to: 'invoices#download', as: :download_invoice
    post 'invoices/cancel', to: 'invoices#cancel', as: :cancel_invoice
    post 'invoices/add_credit', to: 'invoices#add_credit', as: :add_credit
    post 'invoices/pay', to: 'invoices#pay', as: :pay
    get 'invoices/callback', to: 'invoices#callback', as: :callback
    post 'invoices/send_to_recipient', to: 'invoices#send_to_recipient', as: :send_invoice
    resources :invoices, only: %i[index show]

    get 'account/activities', to: 'account#index', as: :account_activities
    post 'account/update_balance_auto_reload', to: 'account#update_balance_auto_reload',
                                               as: :update_balance_auto_reload
    get 'account/disable_balance_auto_reload', to: 'account#disable_balance_auto_reload',
                                               as: :disable_balance_auto_reload
    post 'account/switch_user', to: 'account#switch_user', as: :switch_user
    resource :account, controller: :account, only: %i[show update]

    get 'notifications/:id/mark_as_read', to: 'notifications#mark_as_read',
                                          as: :mark_as_read_notification

    get 'stats/market_share/distribution_data', to: 'stats/market_share#distribution_data',
                                                as: 'market_share_distribution_data'
    get 'stats/market_share/growth_rate_data', to: 'stats/market_share#growth_rate_data',
                                               as: 'market_share_growth_rate_data'
    get 'stats/market_share(/:type)', to: 'stats/market_share#index', as: 'market_share'

    resource :xml_console, only: %i[show create], controller: 'xml_console' do
      collection do
        get 'load'
      end
    end

    resources :api_users, except: %i[new edit] do
      member do
        post 'verify', to: 'api_users#verify'
        get 'download_poi', to: 'api_users#download_poi'
        post 'approve_verification', to: 'api_users#approve_verification'
        post 'reject_verification', to: 'api_users#reject_verification'
      end
      resources :certificates, only: %i[show] do
        member do
          get 'download/:type', to: 'certificates#download', as: :download
        end
      end
    end
    resources :white_ips, except: %i[new edit]
    resources :certificates, only: %i[create] do
      scope module: :certificates do
        post 'p12', to: 'p12#create', as: :create_p12, on: :collection
      end
    end
  end
end
# rubocop:enable Metrics/BlockLength
