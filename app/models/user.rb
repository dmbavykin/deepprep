class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :lockable, :timeoutable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :trackable,
         :omniauthable, omniauth_providers: [ :google_oauth2 ]

  has_many :interviews, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :support_requests, dependent: :destroy

  def self.from_omniauth(auth)
    email = auth.info.email
    where("(provider = :provider AND uid = :uid) OR email = :email", provider: auth.provider, uid: auth.uid, email:)
      .first_or_create do |user|
      user.email = email
      user.provider = auth.provider
      user.uid = auth.uid
      user.password = Devise.friendly_token[0, 20]
      user.confirmed_at = Time.current
      user.name = auth.info.name
    end
  end
end
