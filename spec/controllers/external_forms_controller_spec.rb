#  Copyright (c) 2012-2019, GLP Schweiz. This file is part of
#  hitobito_glp and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_glp.

require "spec_helper"

describe ExternalFormsController do
  # The loader embeds the form as a JSON string literal, so decode it the way the browser does.
  def form_html
    JSON.parse(response.body[/var FORM_CONTENT = (.*);/, 1])
  end

  context "GET #loader with an unknown role" do
    render_views
    let(:payload) { %("><img src=x onerror=alert(1)>) }

    it "escapes the submitted role instead of rendering it as markup" do
      get :loader, params: {role: payload}, format: :js
      expect(response.body).not_to include("<img")
      expect(form_html).to include("value='&quot;&gt;&lt;img src=x onerror=alert(1)&gt;'")
    end

    it "keeps rendering the form the same way as before for unknown roles" do
      get :loader, params: {role: "unknown"}, format: :js
      expect(form_html).to include("value='unknown'")
      expect(form_html).not_to include("externally_submitted_person[address]")
    end
  end

  context "GET #index" do
    it "gets index without any errors." do
      get :index
    end
  end

  context "GET #loader" do
    render_views
    it "renders without any errors." do
      get :loader, format: :js
      expect(response.body).to match(%r{action=.*de/externally_submitted_people})
    end

    it "uses passed language for locale in form action" do
      get :loader, params: {language: :it}, format: :js
      expect(response.body).to match(%r{action=.*it/externally_submitted_people})
    end

    it "places message below form" do
      get :loader, format: :js
      expect(Capybara.string(form_html)).to have_css("form ~ #hitobito-external-form-message")
    end

    context "jglp" do
      it "checkbox is present for role mitglied" do
        get :loader, params: {role: "mitglied"}, format: :js
        expect(response.body).to match(%r{label for='jglp'})
      end

      it "checkbox is absent for role sympathisant" do
        get :loader, params: {role: "sympathisant"}, format: :js
        expect(response.body).not_to match(%r{label for='jglp'})
      end

      it "checkbox is absent for role medien_und_dritte" do
        get :loader, params: {role: "medien_und_dritte"}, format: :js
        expect(response.body).not_to match(%r{label for='jglp'})
      end
    end
  end
end
