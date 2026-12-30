# frozen_string_literal: true

require "spec_helper"

RSpec.describe FmRest::Spyke::Model::ContainerFields do
  let :test_class do
    fmrest_spyke_class do
      attributes name: "Name"

      container :photo, field_name: "Photo Field"
      container :document
    end
  end

  describe ".container" do
    it "defines a method for the container field that returns a ContainerField" do
      record = test_class.new

      expect(record).to respond_to(:photo)
      expect(record.photo).to be_a(FmRest::Spyke::ContainerField)
    end

    it "uses the given :field_name as the container's name" do
      expect(test_class.new.photo.name).to eq("Photo Field")
    end

    it "uses the method name as the container's name when no :field_name is given" do
      expect(test_class.new.document.name).to eq(:document)
    end

    it "returns the same ContainerField instance on subsequent calls" do
      record = test_class.new

      expect(record.photo).to equal(record.photo)
    end

    it "returns a different ContainerField instance for each record" do
      expect(test_class.new.photo).to_not equal(test_class.new.photo)
    end

    it "returns a ContainerField bound to the record's container field data" do
      stub_session_login

      container_url = "https://example.com/Streaming_SSL/MainDB/6A6A6A6A.png?RCType=EmbeddedRCFileProcessor"

      stub_request(:get, fm_url(layout: "TestClass", id: 1)).to_return_fm(
        data: [{ recordId: "1", modId: "1", fieldData: { "Name" => "Bee", "Photo Field" => container_url } }]
      )

      expect(test_class.find(1).photo.url).to eq(container_url)
    end
  end
end
